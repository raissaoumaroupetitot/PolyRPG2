import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:flutter/material.dart';

class UserCard extends StatelessWidget {
  final String username;
  final String avatarUrl;
  final VoidCallback onAddFriend;
  final VoidCallback onBlock;

  const UserCard({
    super.key,
    required this.username,
    required this.avatarUrl,
    required this.onAddFriend,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF827C5A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(radius: 30, backgroundImage: AssetImage("$avatarUrl")),

            const SizedBox(width: 20),

            Expanded(
              child: Text(
                username,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: FontFamily.PAPYRUS,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),

            IconButton(
              icon: const Icon(
                Icons.person_add_outlined,
                color: Colors.white,
                size: 30,
              ),
              onPressed: onAddFriend,
            ),
            IconButton(
              icon: const Icon(Icons.block, color: Colors.white, size: 30),
              onPressed: onBlock,
            ),
          ],
        ),
      ),
    );
  }
}
