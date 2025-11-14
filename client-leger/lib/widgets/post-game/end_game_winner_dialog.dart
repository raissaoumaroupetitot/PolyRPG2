import 'package:flutter/material.dart';

class EndGameWinnerDialog extends StatelessWidget {
  final Map<String, dynamic> endGameData;
  final VoidCallback onClose;

  const EndGameWinnerDialog({
    Key? key,
    required this.endGameData,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.45,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color.fromRGBO(49, 45, 34, 1),
              Color.fromRGBO(79, 73, 62, 1),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title with primary gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.35, 0.65, 1.0],
                  colors: [
                    Color.fromRGBO(130, 123, 46, 1),
                    Color.fromRGBO(255, 246, 121, 1),
                    Color.fromRGBO(255, 246, 121, 1),
                    Color.fromRGBO(154, 147, 62, 1),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: const Text(
                "Fin de la partie",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Papyrus',
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: Color.fromRGBO(0, 0, 0, 1),
                  shadows: [
                    Shadow(
                      blurRadius: 3.0,
                      color: Color.fromRGBO(0, 0, 0, 0.3),
                      offset: Offset(1.0, 1.0),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(80, 24, 80, 24),
              child: Text(
                "Le gagnant est: ${endGameData['winner']?['name'] ?? 'Inconnu'}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Papyrus',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color.fromRGBO(255, 255, 255, 1),
                ),
              ),
            ),

            // Winner Image Container
            if (endGameData['winner']?['avatar']?['src'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left leaf decoration
                      Image.asset(
                        'assets/images/leaves/leafL_light.webp',
                        height: 240,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(height: 240, width: 80),
                      ),

                      // Winner avatar
                      Container(
                        height: 240,
                        width: 240,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(80),
                          border: Border.all(
                            color: const Color.fromRGBO(255, 249, 144, 1),
                            width: 3.2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(80),
                          child: Image.asset(
                            endGameData['winner']['avatar']['src'],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.person,
                              size: 120,
                              color: Color.fromRGBO(255, 249, 144, 1),
                            ),
                          ),
                        ),
                      ),

                      // Right leaf decoration
                      Image.asset(
                        'assets/images/leaves/leafR_light.webp',
                        height: 240,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(height: 240, width: 80),
                      ),
                    ],
                  ),
                ),
              ),

            // Close button
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onClose();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(255, 249, 144, 1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ).copyWith(
                      backgroundColor: WidgetStateProperty.resolveWith<Color>((
                        Set<WidgetState> states,
                      ) {
                        if (states.contains(WidgetState.hovered)) {
                          return const Color.fromRGBO(186, 173, 111, 1);
                        }
                        return const Color.fromRGBO(255, 249, 144, 1);
                      }),
                    ),
                    child: const Text(
                      "Fermer",
                      style: TextStyle(
                        fontFamily: 'Papyrus',
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: Color.fromRGBO(0, 0, 0, 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function pour afficher le dialog facilement
Future<void> showEndGameWinnerDialog(
  BuildContext context, {
  required Map<String, dynamic> endGameData,
  required VoidCallback onClose,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => EndGameWinnerDialog(
      endGameData: endGameData,
      onClose: onClose,
    ),
  );
}