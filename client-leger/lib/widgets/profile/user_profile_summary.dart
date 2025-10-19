import 'package:client_leger/models/user_profile.dart';
import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Compact header widget showing the current user's avatar and username.
class UserProfileSummary extends StatelessWidget {
  const UserProfileSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<UserProfile?>(
      stream: ServiceLocator.auth.currentUserProfileStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 160,
            width: 160,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          );
        }

        final profile = snapshot.data;
        final avatarPath = profile?.avatarURL ?? '';

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(80),
              child: avatarPath.isNotEmpty
                  ? Image.asset(
                      avatarPath,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      color: Colors.white24,
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 200,
              child: Text(
                profile?.username ?? user.email ?? 'Utilisateur',
                maxLines: 1,
                textAlign: TextAlign.start,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: FontFamily.PAPYRUS,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
