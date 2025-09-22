import 'package:client_leger/widgets/forms/character-forms.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'game_item.dart';

class GameCard extends StatelessWidget {
  static const double cardSize = 250;
  final GameItem game;
  final String fontFamily;
  const GameCard({required this.game, required this.fontFamily, super.key});

  @override
  Widget build(BuildContext context) {
    // Debug print to inspect image string
    return GestureDetector(
      onTap: () {
        showDialog(context: context, builder: (_) => const CharacterForms());
      },
      child: Container(
        height: cardSize,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Container(
              width: cardSize,
              height: cardSize,
              color: Colors.black12,
              child: game.image.isNotEmpty
                  ? (game.image.startsWith('data:image')
                        ? Image.memory(
                            base64Decode(game.image.split(',').last),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 40),
                          )
                        : Image.network(
                            game.image,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 40),
                          ))
                  : const Icon(Icons.image, size: 40),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${game.dimension} x ${game.dimension} • ${game.mode}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 24,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(game.lastModification),
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: Colors.black54,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.tryParse(iso);
      if (d == null) return '';
      String two(int n) => n.toString().padLeft(2, '0');
      return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
    } catch (_) {
      return '';
    }
  }
}
