import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/shop/shop_service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/utils/images/background_manager.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final ShopService _shop;

  @override
  void initState() {
    super.initState();
    _shop = ServiceLocator.shop;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppHeader(
                  title: 'Paramètres',
                  onBack: () => Navigator.of(context).maybePop(),
                  onTapShop: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const ShopPage()),
                    );
                  },
                  onTapLogout: () => performLogoutFlow(context),
                ),
                const Divider(color: Colors.white, height: 16, thickness: 1),
                const SizedBox(height: 8),
                DefaultTabController(
                  length: 3,
                  child: Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TabBar(
                              isScrollable: true,
                              indicatorColor: Colors.amber,
                              labelColor: Colors.amber,
                              unselectedLabelColor: Colors.white70,
                              labelStyle: const TextStyle(
                                fontFamily: FontFamily.PAPYRUS,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                              tabs: const [
                                Tab(text: 'Visuel et Langues'),
                                Tab(text: 'Édition de compte'),
                                Tab(text: 'Statistiques du compte'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _VisualAndLanguageTab(shop: _shop),
                              _PlaceholderTab(label: 'Édition de compte'),
                              _PlaceholderTab(label: 'Statistiques du compte'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  const _PlaceholderTab({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label — À venir',
        style: const TextStyle(
          color: Colors.white70,
          fontFamily: FontFamily.PAPYRUS,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _VisualAndLanguageTab extends StatefulWidget {
  final ShopService shop;
  const _VisualAndLanguageTab({required this.shop});

  @override
  State<_VisualAndLanguageTab> createState() => _VisualAndLanguageTabState();
}

class _VisualAndLanguageTabState extends State<_VisualAndLanguageTab> {
  String _language = 'fr';
  String? _tempSelectedBackgroundFile;

  String _assetForBackgroundUrl(String url) {
    try {
      final uri = Uri.parse(url);
      String filename = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : url.split('/').last;
      filename = filename.trim();
      return 'assets/images/backgrounds/$filename';
    } catch (_) {
      final fallback = url.split('/').last.trim();
      return 'assets/images/backgrounds/$fallback';
    }
  }

  String _filenameFromAny(String pathOrUrl) {
    return pathOrUrl.split('/').last.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          const _SectionTitle('Langue'),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.language, color: Colors.white70),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _language,
                dropdownColor: const Color(0xFF2A2A2A),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'fr', child: Text('Français')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                ],
                onChanged: (v) => setState(() => _language = v ?? 'fr'),
              ),
              const SizedBox(width: 16),
            ],
          ),
          const SizedBox(height: 24),

          // Backgrounds
          const _SectionTitle("Fonds d'écran"),
          const SizedBox(height: 8),
          FutureBuilder(
            future: _loadOwnedBackgroundItems(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text(
                  'Erreur: ${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent),
                );
              }
              final items = snapshot.data!;
              if (items.isEmpty) {
                return Text(
                  "Vous ne possédez aucun fond d'écran. Visitez la boutique pour en acheter!",
                  style: TextStyle(color: Colors.white70),
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  const desiredTileWidth = 260.0;
                  int columns = (constraints.maxWidth / desiredTileWidth)
                      .floor();
                  if (columns < 1) columns = 1;
                  if (columns > 4) columns = 4;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final b = items[i];
                      final assetPath = _assetForBackgroundUrl(b.imageUrl);
                      final filename = _filenameFromAny(assetPath);
                      final isSelected =
                          _tempSelectedBackgroundFile == filename;
                      return GestureDetector(
                        onTap: () => _applyBackground(filename),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            border: Border.all(
                              color: isSelected ? Colors.amber : Colors.white24,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    assetPath,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                b.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Cliquer pour appliquer',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.amber
                                      : Colors.white60,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),

          const SizedBox(height: 24),
          const _SectionTitle('Thème'),
          const SizedBox(height: 8),
          const Text(
            'Parcourez plus de thèmes via la Boutique (bouton en haut).',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Future<List<dynamic>> _loadOwnedBackgroundItems() async {
    final all = await widget.shop.getAvailableBackgrounds();
    final ownedFilenames = (await widget.shop.getOwnedBackgroundFilenames())
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    if (ownedFilenames.isEmpty) return <dynamic>[];

    final filtered = all.where((b) {
      final assetPath = _assetForBackgroundUrl(b.imageUrl);
      final filename = _filenameFromAny(assetPath);
      return ownedFilenames.contains(filename);
    }).toList();

    return filtered;
  }

  Future<void> _applyBackground(String filename) async {
    AppMenuBackground.setByFilename(filename);
    setState(() => _tempSelectedBackgroundFile = filename);

    try {
      await widget.shop.selectBackgroundByFilename(filename);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fond d\'écran appliqué'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible d\'enregistrer le fond: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontFamily: FontFamily.PAPYRUS,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
