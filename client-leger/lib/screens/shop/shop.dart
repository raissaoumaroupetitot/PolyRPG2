import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/shop/shop_service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/shop/shop_card.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:flutter/material.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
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
                  title: 'Boutique',
                  onBack: () => Navigator.of(context).maybePop(),
                  onTapSettings: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    );
                  },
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
                                Tab(text: "Icônes d'Avatar"),
                                Tab(text: "Fonds d'écran"),
                                Tab(text: 'Thèmes visuels'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Avatars
                              _AvatarsTab(shop: _shop),
                              // Backgrounds
                              _BackgroundsTab(shop: _shop),
                              // Themes
                              _ThemesTab(shop: _shop),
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

class _AvatarsTab extends StatelessWidget {
  final ShopService shop;
  const _AvatarsTab({required this.shop});

  @override
  Widget build(BuildContext context) {
    String _assetForAvatarName(String name) {
      final safe = name.trim();
      return 'assets/images/characters/$safe.webp';
    }

    return FutureBuilder(
      future: shop.getAvailableAvatars(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Erreur: ${snapshot.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }
        final items = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              int columns = 4;

              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 24,
                  crossAxisSpacing: 24,
                  childAspectRatio:
                      0.6, // taller tiles to prevent bottom overflow
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final a = items[i];
                  return ShopCard(
                    imageUrl: _assetForAvatarName(a.name),
                    title: a.name,
                    subtitle: '${a.price} drachma',
                    useAsset: true,
                    imageScale: 1.0, // zoom for avatars
                    imageFlex: 3, // make the image area taller
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _BackgroundsTab extends StatelessWidget {
  final ShopService shop;
  const _BackgroundsTab({required this.shop});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: shop.getAvailableBackgrounds(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Erreur: ${snapshot.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }
        final items = snapshot.data!;
        // Map server-provided image URLs to local asset paths by filename
        String assetForBackgroundUrl(String url) {
          try {
            // Extract the last path segment (filename) even if the URL is absolute, relative, or has query params
            final uri = Uri.parse(url);
            String filename = uri.pathSegments.isNotEmpty
                ? uri.pathSegments.last
                : url.split('/').last;
            // Some entries might contain accidental spaces or copies; trim and normalize
            filename = filename.trim();
            return 'assets/images/backgrounds/$filename';
          } catch (_) {
            // Fallback: assume the string already resembles a filename
            final fallback = url.split('/').last.trim();
            return 'assets/images/backgrounds/$fallback';
          }
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              int columns = 3;

              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final b = items[i];
                  return ShopCard(
                    imageUrl: assetForBackgroundUrl(b.imageUrl),
                    title: b.title,
                    subtitle: '${b.price} drachma',
                    useAsset: true,
                    imageFit: BoxFit.cover,
                    cornerRadius: 16,
                    imageAspectRatio: 2,
                    imageScale: 1.2, // zoom for background
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _ThemesTab extends StatelessWidget {
  final ShopService shop;
  const _ThemesTab({required this.shop});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: shop.getAvailableThemes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Erreur: ${snapshot.error}',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }
        final items = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 3.2,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final t = items[i];
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        t.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      t.owned ? 'Possédé' : '${t.price} drachma',
                      style: TextStyle(
                        color: t.owned ? Colors.greenAccent : Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
