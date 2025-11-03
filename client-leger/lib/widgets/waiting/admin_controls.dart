import 'package:flutter/material.dart';
import 'package:client_leger/widgets/theme/app_primary_button.dart';

class AdminControls extends StatelessWidget {
  final VoidCallback onStartGame;
  final double? startButtonFontSize;

  const AdminControls({
    super.key,
    required this.onStartGame,
    this.startButtonFontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppPrimaryButton(
                label: 'Démarrer la partie',
                height: 56,
                fontSize: startButtonFontSize ?? 25,
                onPressed: onStartGame,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
