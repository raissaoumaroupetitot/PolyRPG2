import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';

class LobbyPlayerCard extends StatelessWidget {
  final String name;
  final String status; // 'admin' | 'bot' | 'regular-player'
  final String behavior; // 'aggressive' | 'defensive' | 'sentient'
  final String avatarPath; // asset path if available; fallback handled
  final bool isKickVisible;
  final VoidCallback? onKick;

  const LobbyPlayerCard({
    super.key,
    required this.name,
    required this.status,
    required this.behavior,
    required this.avatarPath,
    this.isKickVisible = false,
    this.onKick,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = status.toLowerCase().contains('admin');
    final isBot = status.toLowerCase().contains('bot');

    final borderColor = behavior == 'aggressive'
        ? const Color.fromARGB(255, 159, 0, 0)
        : (behavior == 'defensive'
              ? const Color.fromARGB(255, 0, 17, 169)
              : Colors.black);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Scale elements based on available width per card
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final cardHeight = h.isFinite ? h : 280.0;
        final nameFontSize = (w * 0.07).clamp(16.0, 28.0);
        final iconSize = (w * 0.06).clamp(16.0, 22.0);
        final kickSize = (w * 0.07).clamp(18.0, 26.0);
        final avatarSize = (w * 0.6).clamp(120.0, 200.0);
        final borderWidth = (w * 0.01).clamp(2.0, 3.0);
        final motifHeight = (cardHeight * 0.07).clamp(16.0, 24.0);

        return Container(
          height: cardHeight,
          decoration: _bgDecoration(isAdmin: isAdmin, isBot: isBot),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _motif(isAdmin: isAdmin, isBot: isBot, height: motifHeight),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isAdmin
                        ? const [
                            Color(0xFF878252),
                            Color(0xFFFFEB89),
                            Color(0xFFFFEA82),
                            Color(0xFF756C42),
                          ]
                        : isBot
                        ? const [
                            Color(0xFF7B7B7B),
                            Color(0xFFCCCCCC),
                            Color(0xFFE3E3E3),
                            Color(0xFF848484),
                          ]
                        : const [
                            Color(0xFF0C0C0C),
                            Color(0xFF242424),
                            Color(0xFF303030),
                            Color(0xFF0C0C0C),
                          ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  border: const Border(
                    right: BorderSide(color: Colors.black, width: 2),
                    bottom: BorderSide(color: Colors.black, width: 2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isKickVisible && !isAdmin)
                      GestureDetector(
                        onTap: onKick,
                        child: Container(
                          width: kickSize,
                          height: kickSize,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: iconSize,
                            color: isBot ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    Flexible(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.PAPYRUS,
                          fontWeight: FontWeight.w900,
                          color: isAdmin || isBot ? Colors.black : Colors.white,
                          fontSize: nameFontSize,
                        ),
                      ),
                    ),
                    if (isBot)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Icon(
                          Icons.android,
                          size: iconSize,
                          color: behavior == 'aggressive'
                              ? const Color(0xFF9F0000)
                              : const Color(0xFF1111AA),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: borderColor,
                        width: borderWidth,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _avatar(avatarPath),
                    ),
                  ),
                ),
              ),
              _motif(isAdmin: isAdmin, isBot: isBot, height: motifHeight),
            ],
          ),
        );
      },
    );
  }

  Widget _avatar(String path) {
    if (path.isEmpty) {
      return const ColoredBox(color: Colors.black12);
    }
    // The Angular side uses relative src. On mobile we ship assets with clean names.
    // Try to map known names to local assets.
    final name = _avatarNameFromPath(path);
    final asset =
        'assets/images/characters/${name[0].toUpperCase()}${name.substring(1)}.webp';
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const ColoredBox(color: Colors.black12);
      },
    );
  }

  String _avatarNameFromPath(String s) {
    final last = s.split('/').last;
    final base = last.split('.').first;
    return base.toLowerCase();
  }

  BoxDecoration _bgDecoration({required bool isAdmin, required bool isBot}) {
    if (isAdmin) {
      return const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF490E0E),
            Color(0xFF8E1313),
            Color(0x40811A1A),
            Colors.transparent,
          ],
          stops: [0, 0.33, 0.67, 1],
        ),
      );
    }
    if (isBot) {
      return const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F3147),
            Color(0xFF247398),
            Color(0x994B98B9),
            Colors.transparent,
          ],
          stops: [0, 0.33, 0.67, 1],
        ),
      );
    }
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFA5A5A5),
          Color(0xF2F2F2F2),
          Color(0x99E2E2E2),
          Colors.transparent,
        ],
        stops: [0, 0.33, 0.67, 1],
      ),
    );
  }

  Widget _motif({
    required bool isAdmin,
    required bool isBot,
    double height = 24,
  }) {
    final color = isAdmin
        ? const Color(0xFFFFE45E)
        : (isBot ? Colors.white : Colors.black);
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0),
            color.withOpacity(1),
            color.withOpacity(0.8),
            color.withOpacity(0),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: const [0, 0.1, 0.9, 1],
        ),
      ),
    );
  }
}
