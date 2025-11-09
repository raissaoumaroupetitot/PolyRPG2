import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:flutter/material.dart';

class RankingsPage extends StatelessWidget {
  const RankingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeader(
                title: 'Classements',
                showRankings: false,
                onBack: () => Navigator.of(context).maybePop(),
                onTapShop: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ShopPage()),
                  );
                },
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
              const Expanded(
                child: Center(
                  child: Text(
                    'Classements à venir',
                    style: TextStyle(color: Colors.white70, fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
