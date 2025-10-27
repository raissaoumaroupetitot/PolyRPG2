import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/shop/shop_service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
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
                              _AccountEditTab(shop: _shop),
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

class _AccountEditTab extends StatefulWidget {
  final ShopService shop;
  const _AccountEditTab({required this.shop});

  @override
  State<_AccountEditTab> createState() => _AccountEditTabState();
}

class _AccountEditTabState extends State<_AccountEditTab> {
  late final List<String> _defaultAvatars;
  List<String> _availableAvatars = [];
  String? _initialAvatar; // current from profile
  String? _selectedAvatar;
  bool _loading = true;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _defaultAvatars = List<String>.from(AppAssets.characters);
    _bootstrap();
  }

  String _normalizeAsset(String s) {
    return s.startsWith('./') ? s.substring(2) : s;
  }

  Future<void> _bootstrap() async {
    try {
      final profile = await ServiceLocator.auth.getCurrentUserProfile();
      final currentAvatar = _normalizeAsset(profile?.avatarURL ?? '');

      List<String> purchasableAssets = [];
      try {
        final items = await widget.shop.getAvailableAvatars();
        purchasableAssets = items.map((a) {
          final filename = Uri.parse(a.imageUrl).pathSegments.last;
          return 'assets/images/characters/' + filename;
        }).toList();
      } catch (_) {
        purchasableAssets = [];
      }

      Set<String> ownedAvatarFilenames = {};
      try {
        final ownedUrls = await widget.shop.getOwnedAvatarUrls();
        ownedAvatarFilenames = ownedUrls
            .map((u) => u.trim())
            .where((u) => u.isNotEmpty)
            .map((u) {
              try {
                final uri = Uri.parse(u);
                if (uri.pathSegments.isNotEmpty) {
                  return uri.pathSegments.last.trim();
                }
              } catch (_) {}
              return u.split('/').last.trim();
            })
            .toSet();
      } catch (_) {
        ownedAvatarFilenames = {};
      }

      const restrictedFilenames = {
        'Dionysus.webp',
        'Hades.webp',
        'Persephone.webp',
      };

      // Filter purchasable assets: allow all except restricted ones unless owned
      final filteredPurchasable = purchasableAssets.where((assetPath) {
        final filename = assetPath.split('/').last.trim();
        if (!restrictedFilenames.contains(filename)) return true;
        return ownedAvatarFilenames.contains(filename);
      }).toList();

      final set = <String>{..._defaultAvatars, ...filteredPurchasable};
      final list = set.toList()..sort();

      setState(() {
        _availableAvatars = list;
        _initialAvatar = currentAvatar.isNotEmpty
            ? currentAvatar
            : (list.isNotEmpty ? list.first : null);
        _selectedAvatar = _initialAvatar;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Erreur lors du chargement: $e';
      });
    }
  }

  bool get _hasChanges =>
      _selectedAvatar != null && _selectedAvatar != _initialAvatar;

  Future<void> _save() async {
    if (!_hasChanges || _selectedAvatar == null) return;
    setState(() => _saving = true);
    try {
      await ServiceLocator.userAccount.updateAvatar(_selectedAvatar!);
      if (!mounted) return;
      setState(() {
        _initialAvatar = _selectedAvatar;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Avatar mis à jour avec succès"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Échec de la mise à jour de l'avatar: $e"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
      );
    }

    final canSave = _hasChanges && !_saving;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Avatar'),
          const SizedBox(height: 4),
          const SizedBox(height: 8),
          if (_selectedAvatar != null)
            Row(
              children: [
                const Spacer(),
                ElevatedButton(
                  onPressed: canSave ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canSave ? Colors.amber : Colors.grey,
                    foregroundColor: Colors.black,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sauvegarder'),
                ),
              ],
            ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                int columns = 4;
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.0,
                  ),
                  itemCount: _availableAvatars.length,
                  itemBuilder: (context, i) {
                    final path = _availableAvatars[i];
                    final selected = path == _selectedAvatar;
                    return InkWell(
                      onTap: () => setState(() => _selectedAvatar = path),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? Colors.amber : Colors.white24,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(path, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              path.split('/').last.replaceAll('.webp', ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selected ? Colors.amber : Colors.white70,
                                fontWeight: FontWeight.w600,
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
            ),
          ),
        ],
      ),
    );
  }
}
