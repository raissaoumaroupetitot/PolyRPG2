import 'package:client_leger/screens/authenticate/authenticate.dart';
import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/utils/constants/fonts/fonts-family.dart';
import 'package:client_leger/utils/images/background_manager.dart';
import 'package:flutter/material.dart';

Future<void> performLogoutFlow(BuildContext context) async {
  final confirmed =
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          final goldGradient = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFF2D56D), Color(0xFFE7C84C)],
          );

          ButtonStyle goldBtn({bool primary = false}) =>
              ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF2D56D),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                elevation: primary ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              );

          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            backgroundColor: Colors.transparent,
            child: Align(
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2723).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black87, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 14,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header bar
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: goldGradient,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Déconnexion',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black,
                            fontFamily: FontFamily.PAPYRUS,
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                          ),
                        ),
                      ),

                      // Message
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 22, 24, 10),
                        child: Text(
                          'Voulez-vous vraiment vous déconnecter?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: FontFamily.PAPYRUS,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),

                      // Actions
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              style: goldBtn(),
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text(
                                'Annuler',
                                style: TextStyle(
                                  fontFamily: FontFamily.PAPYRUS,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            ElevatedButton(
                              style: goldBtn(primary: true),
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text(
                                'Se déconnecter',
                                style: TextStyle(
                                  fontFamily: FontFamily.PAPYRUS,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ) ??
      false;

  if (!confirmed) return;

  await ServiceLocator.userAccount.signOut();

  if (!context.mounted) return;
  try {
    await AppBackground.precache(context);
  } catch (_) {}

  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => Authenticate()),
    (route) => false,
  );
}
