import 'package:flutter/material.dart';

class AdminControls extends StatelessWidget {
  final bool isLocked;
  final ValueChanged<bool> onLockChanged;
  final VoidCallback onStartGame;
  final VoidCallback onAddBotAggressive;
  final VoidCallback onAddBotDefensive;

  const AdminControls({
    super.key,
    required this.isLocked,
    required this.onLockChanged,
    required this.onStartGame,
    required this.onAddBotAggressive,
    required this.onAddBotDefensive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Verrouiller la salle',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Switch(value: isLocked, onChanged: onLockChanged),
                ],
              ),
              ElevatedButton(
                onPressed: onStartGame,
                child: const Text('Démarrer la partie'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton(
                onPressed: onAddBotAggressive,
                child: const Text('Ajouter bot (Aggressif)'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onAddBotDefensive,
                child: const Text('Ajouter bot (Défensif)'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
