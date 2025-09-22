import 'package:client_leger/screens/waiting/waiting.dart';
import 'package:client_leger/services/feedback/feedback_service.dart';
import 'package:client_leger/services/forms/form-validators.dart';
import 'package:client_leger/utils/constants/assets/assets.dart';
import 'package:client_leger/widgets/buttons/text-button.dart';
import 'package:client_leger/widgets/statistics/player-creation-stats.dart';
import 'package:client_leger/utils/constants/decoration/box-decoration.dart';
import 'package:client_leger/widgets/forms/character-grid.dart';
import 'package:flutter/material.dart';

class CharacterForms extends StatefulWidget {
  const CharacterForms({super.key, this.onSelectAvatar, this.onConfirm});

  final void Function(String avatarPath)? onSelectAvatar;
  final void Function({
    required String name,
    required String avatarPath,
    required Map<String, int> stats,
  })?
  onConfirm;
  @override
  State<CharacterForms> createState() => _CharacterFormsState();
}

class _CharacterFormsState extends State<CharacterForms> {
  final List<String> characters = AppAssets.characters;
  final List<String> leaves = AppAssets.leaves;
  final TextEditingController _nameController = TextEditingController();
  final GlobalKey<PlayerCreationStatisticState> playerStatsKey = GlobalKey();

  int selectedIndex = 0;
  int leftLeafIndex = 0;
  int rightLeafIndex = 1;

  Map<String, int> _currentStats(PlayerCreationStatisticState s) {
    // Map attack/defense to simple ints based on chosen die, fallback 4
    final attackDie = s.attackValue.contains('(1-6)') ? 6 : 4;
    final defenseDie = s.defenseValue.contains('(1-6)') ? 6 : 4;
    return {
      'life': s.lifeValue,
      'speed': s.speedValue,
      'attackDie': attackDie,
      'defenseDie': defenseDie,
    };
  }

  final gameConfig = {
    "_id": "flutter-mock-001",
    "name": "Game depuis Flutter",
    "description": "Créé via mobile",
    "visible": true,
    "mode": "classic",
    "nbPlayers": 2,
    "image": "default.png",
    // Une grille simple (10x10 de 0)
    "tiles": List.generate(10, (_) => List.filled(10, 0)),
    "dimension": 10,
    "itemPlacement": List.generate(10, (_) => List.filled(10, 0)),
    "isSelected": true,
    // ISO string suffit pour un Date côté TS
    "lastModification": DateTime.now().toIso8601String(),
  };

  void validateAll(BuildContext context) {
    final error = FormValidators.runAll([
      () => FormValidators.validateStats(
        isSpeedOrLifeSelected:
            playerStatsKey.currentState?.isSpeedOrLifeSelected ?? false,
        isAttackOrDefenseSelected:
            playerStatsKey.currentState?.isAttackOrDefenseSelected ?? false,
      ),
    ]);

    if (error != null) {
      FeedbackService.show(context, error);
      return;
    }
    final stats = _currentStats(playerStatsKey.currentState!);
    final name = _nameController.text.trim();
    final avatarPath = characters[selectedIndex];
    widget.onConfirm?.call(name: name, avatarPath: avatarPath, stats: stats);
    Navigator.pop(context, {
      'name': name,
      'avatarPath': avatarPath,
      'stats': stats,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(16),
        decoration: kBoxDecoration,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: CharacterGrid(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      characters: characters,
                      selectedIndex: selectedIndex,
                      onSelect: (index) {
                        setState(() {
                          selectedIndex = index;
                        });
                        // Notify selection so the socket can send SelectCharacter
                        widget.onSelectAvatar?.call(characters[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 20),

            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 47),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 143,
                                  child: Image.asset(
                                    AppAssets.leaves[leftLeafIndex],
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                SizedBox(
                                  width: 220,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    clipBehavior: Clip.hardEdge,
                                    child: Image.asset(
                                      characters[selectedIndex],
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 143,
                                  child: Image.asset(
                                    AppAssets.leaves[rightLeafIndex],
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 50),
                          PlayerCreationStatistic(key: playerStatsKey),
                          const SizedBox(height: 10),

                          Padding(
                            padding: const EdgeInsets.only(right: 25),
                            child: TextButtonWidget(
                              text: "Confirmer",
                              fontSize: 25,
                              onPressed: () {
                                // validateAll(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        WaitingPage(roomCode: "123456"),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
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
