import 'package:flutter/material.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:easy_localization/easy_localization.dart';

class WaitingHeader extends StatelessWidget {
  final String roomCode;
  final String mapName;
  final String mode;
  final String availability; // 'public' | 'friends-only' | ''
  final int entryFee;
  final bool showBotAction;
  final VoidCallback? onAddBot;
  final bool isLocked;
  final ValueChanged<bool>? onLockChanged;
  final bool canToggleLock;
  const WaitingHeader({
    super.key,
    required this.roomCode,
    required this.mapName,
    this.mode = '',
    this.availability = '',
    this.entryFee = 0,
    this.showBotAction = false,
    this.onAddBot,
    this.isLocked = false,
    this.onLockChanged,
    this.canToggleLock = true,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
      child: SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (mapName.isNotEmpty) _pill(text: mapName, highlight: true),
                  if (mode.isNotEmpty) _pill(text: mode.tr()),
                  if (availability.isNotEmpty)
                    _pill(text: _availabilityLabel(availability)),
                  if (!entryFee.isNaN) _pill(text: _entryFeeLabel(entryFee)),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBotAction)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _botButton(onAddBot),
                  ),
                const SizedBox(width: 16),
                if (canToggleLock)
                  _lockControl(
                    isLocked: isLocked,
                    onChanged: canToggleLock ? onLockChanged : null,
                    enabled: canToggleLock,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill({required String text, bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: highlight ? 0.35 : 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: highlight ? Colors.amber : Colors.white,
          fontSize: 17,
          fontFamily: FontFamily.PAPYRUS,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _availabilityLabel(String raw) {
    switch (raw) {
      case 'friends-only':
        return 'GAME_CREATION.FRIENDS_ONLY'.tr();
      case 'public':
        return 'GAME_CREATION.EVERYONE'.tr();
      default:
        return raw;
    }
  }

  String _entryFeeLabel(int fee) => '${'GAME_CREATION.ENTRY_FEE'.tr()} : $fee\$';

  Widget _lockControl({
    required bool isLocked,
    ValueChanged<bool>? onChanged,
    bool enabled = true,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: enabled ? 0.35 : 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'WAITING_PAGE.LOCK'.tr(),
            style: const TextStyle(
              fontSize: 15,
              fontFamily: FontFamily.PAPYRUS,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Switch(value: isLocked, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _botButton(VoidCallback? onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🤖', style: TextStyle(fontSize: 26)),
              const SizedBox(width: 8),
              Text(
                'WAITING_PAGE.ADD_BOT'.tr(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: FontFamily.PAPYRUS,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}