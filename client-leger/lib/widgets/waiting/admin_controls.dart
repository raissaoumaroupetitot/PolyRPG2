import 'package:flutter/material.dart';

class AdminControls extends StatelessWidget {
  final VoidCallback onStartGame;

  const AdminControls({super.key, required this.onStartGame});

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
              ElevatedButton(
                onPressed: onStartGame,
                child: const Text('Démarrer la partie'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
