import 'dart:math' as math;
import 'package:client_leger/screens/join-session/join-session.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:client_leger/widgets/theme/app_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';

class SessionListPage extends StatelessWidget {
  const SessionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ThemedBackground(
            child: SafeArea(
              child: Column(
                children: [
                  AppHeader(
                    title: 'Parties en attente',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Divider(color: Colors.white70),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24.0,
                              ),
                              child: Text(
                                'Aucune partie pour le moment',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: FontFamily.PAPYRUS,
                                  fontSize: 26,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const horizontalPadding = 20.0;
                            const gap = 100.0;
                            final totalWidth = constraints.maxWidth;
                            final available =
                                totalWidth - (horizontalPadding * 2) - gap;
                            final btnWidth = math.min(320.0, available / 2);

                            return Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  SizedBox(
                                    width: btnWidth,
                                    height: 60,
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          Navigator.of(context).maybePop(),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: Colors.white70,
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Retour',
                                        style: TextStyle(
                                          fontFamily: FontFamily.PAPYRUS,
                                          fontSize: 22,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: gap),
                                  AppPrimaryButton(
                                    label: 'Joindre avec un code',
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => JoinSession(),
                                        ),
                                      );
                                    },
                                    width: btnWidth,
                                    height: 60,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
