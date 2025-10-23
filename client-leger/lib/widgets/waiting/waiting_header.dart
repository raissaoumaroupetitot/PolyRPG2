import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';

class WaitingHeader extends StatelessWidget {
  final String roomCode;
  final String mapName;
  final String mode;
  final String availability; // 'public' | 'friends-only' | ''
  const WaitingHeader({
    super.key,
    required this.roomCode,
    required this.mapName,
    this.mode = '',
    this.availability = '',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, left: 64.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mapName.isNotEmpty) _pill(text: mapName, highlight: true),
            if (mapName.isNotEmpty) const SizedBox(width: 16),
            if (mode.isNotEmpty) _pill(text: mode),
            if (mode.isNotEmpty) const SizedBox(width: 16),
            if (availability.isNotEmpty)
              _pill(text: _availabilityLabel(availability)),
            if (availability.isNotEmpty) const SizedBox(width: 16),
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
                  fontSize: 32,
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

  Widget _pill({required String text, bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(highlight ? 0.35 : 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: highlight ? Colors.amber : Colors.white,
          fontSize: 20,
          fontFamily: FontFamily.PAPYRUS,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _availabilityLabel(String raw) {
    switch (raw) {
      case 'friends-only':
        return 'Amis seulement';
      case 'public':
        return 'Tout le monde';
      default:
        return raw;
    }
  }
}
