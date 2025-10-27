import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/shop/shop_service.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/shop/shop_card.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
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
                  showShop: false,
                  onBack: () => Navigator.of(context).maybePop(),
                  onTapSettings: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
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

class _AvatarsTab extends StatefulWidget {
  final ShopService shop;
  const _AvatarsTab({required this.shop});

  @override
  State<_AvatarsTab> createState() => _AvatarsTabState();
}

class _AvatarsTabState extends State<_AvatarsTab> {
  late Future<void> _loadFuture;
  List<dynamic> _items = [];
  Set<String> _owned = {};
  int _balance = 0;
  final Set<String> _purchasing = {};

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadData();
  }

  Future<void> _loadData() async {
    final items = await widget.shop.getAvailableAvatars();
    final ownedUrls = await widget.shop.getOwnedAvatarUrls();
    final owned = ownedUrls.map((s) => s.split('/').last.trim()).toSet();
    final balance = await ServiceLocator.userAccount.getBalance();
    setState(() {
      _items = items;
      _owned = owned;
      _balance = balance;
    });
  }

  String _assetForAvatarName(String name) {
    final safe = name.trim();
    return 'assets/images/characters/$safe.webp';
  }

  String _filenameForAvatarName(String name) => '${name.trim()}.webp';

  Future<void> _purchase(String filename, int price) async {
    if (_purchasing.contains(filename)) return;
    setState(() => _purchasing.add(filename));
    try {
      final updatedOwned = await widget.shop.purchaseAvatarByFilename(
        filename,
        price,
      );
      final newBalance = await ServiceLocator.userAccount.getBalance();
      setState(() {
        _owned = updatedOwned.toSet();
        _balance = newBalance;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Achat réussi')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Achat échoué: $e')));
      }
    } finally {
      if (mounted) setState(() => _purchasing.remove(filename));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadFuture,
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
        final items = _items;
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
                  childAspectRatio: 0.6,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final a = items[i];
                  final assetPath = _assetForAvatarName(a.name);
                  final filename = _filenameForAvatarName(a.name);
                  final owned = _owned.contains(filename);
                  final affordable = _balance >= (a.price as int);
                  final busy = _purchasing.contains(filename);

                  Widget action;
                  if (owned) {
                    action = ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        disabledBackgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Possédé'),
                    );
                  } else if (!affordable) {
                    action = ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: Colors.grey.shade700,
                        foregroundColor: Colors.white70,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Solde insuffisant'),
                    );
                  } else {
                    action = ElevatedButton(
                      onPressed: busy
                          ? null
                          : () => _purchase(filename, a.price as int),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Acheter'),
                    );
                  }

                  return ShopCard(
                    imageUrl: assetPath,
                    title: a.name,
                    subtitle: '${a.price} drachma',
                    useAsset: true,
                    imageScale: 1.0,
                    imageFlex: 3,
                    dimmed: owned,
                    badgeText: owned ? 'Possédé' : null,
                    centerAction: true,
                    actionFullWidth: true,
                    action: action,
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

class _BackgroundsTab extends StatefulWidget {
  final ShopService shop;
  const _BackgroundsTab({required this.shop});

  @override
  State<_BackgroundsTab> createState() => _BackgroundsTabState();
}

class _BackgroundsTabState extends State<_BackgroundsTab> {
  late Future<void> _loadFuture;
  List<dynamic> _items = [];
  Set<String> _owned = {};
  int _balance = 0;
  final Set<String> _purchasing = {};

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadData();
  }

  Future<void> _loadData() async {
    final items = await widget.shop.getAvailableBackgrounds();
    final owned = (await widget.shop.getOwnedBackgroundFilenames()).toSet();
    final balance = await ServiceLocator.userAccount.getBalance();
    setState(() {
      _items = items;
      _owned = owned;
      _balance = balance;
    });
  }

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

  String _filenameFromAny(String pathOrUrl) => pathOrUrl.split('/').last.trim();

  Future<void> _purchase(String filename, int price) async {
    if (_purchasing.contains(filename)) return;
    setState(() => _purchasing.add(filename));
    try {
      final updatedOwned = await widget.shop.purchaseBackgroundByFilename(
        filename,
        price,
      );
      // Refresh balance from backend to reflect deduction
      final newBalance = await ServiceLocator.userAccount.getBalance();
      setState(() {
        _owned = updatedOwned.toSet();
        _balance = newBalance;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Achat réussi')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Achat échoué: $e')));
      }
    } finally {
      if (mounted) setState(() => _purchasing.remove(filename));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadFuture,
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
        final items = _items;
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
                  childAspectRatio: 0.95,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final b = items[i];
                  final assetPath = _assetForBackgroundUrl(b.imageUrl);
                  final filename = _filenameFromAny(assetPath);
                  final owned = _owned.contains(filename);
                  final affordable = _balance >= (b.price as int);
                  final busy = _purchasing.contains(filename);

                  Widget action;
                  if (owned) {
                    action = ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        disabledBackgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Possédé'),
                    );
                  } else if (!affordable) {
                    action = ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor: Colors.grey.shade700,
                        foregroundColor: Colors.white70,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Solde insuffisant'),
                    );
                  } else {
                    action = ElevatedButton(
                      onPressed: busy
                          ? null
                          : () => _purchase(filename, b.price as int),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Acheter'),
                    );
                  }

                  return ShopCard(
                    imageUrl: assetPath,
                    title: b.title,
                    subtitle: '${b.price} drachma',
                    useAsset: true,
                    imageFit: BoxFit.cover,
                    cornerRadius: 16,
                    imageAspectRatio: 2,
                    imageScale: 1.25,
                    dimmed: owned,
                    badgeText: owned ? 'Possédé' : null,
                    centerAction: true,
                    actionFullWidth: true,
                    action: action,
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
