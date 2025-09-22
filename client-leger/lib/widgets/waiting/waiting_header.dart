import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';

class WaitingHeader extends StatelessWidget {
  final String roomCode;
  final String mapName;
  const WaitingHeader({
    super.key,
    required this.roomCode,
    required this.mapName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mapName.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Carte: $mapName',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 20,
                    fontFamily: FontFamily.PAPYRUS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (mapName.isNotEmpty) const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Code: $roomCode',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: FontFamily.PAPYRUS,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
