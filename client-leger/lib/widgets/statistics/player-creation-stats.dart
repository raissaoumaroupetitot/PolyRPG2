import 'package:client_leger/widgets/statistics/stat-row.dart';
import 'package:client_leger/widgets/statistics/stat_action_button.dart';
import 'package:flutter/material.dart';

class PlayerCreationStatistic extends StatefulWidget {
  const PlayerCreationStatistic({super.key});
  @override
  State<PlayerCreationStatistic> createState() =>
      PlayerCreationStatisticState();
}

class PlayerCreationStatisticState extends State<PlayerCreationStatistic> {
  int maxStatValue = 6;
  int minStatValue = 4;
  int lifeValue = 4;
  int speedValue = 4;
  String attackValue = "4";
  String defenseValue = "4";
  bool isSpeedOrLifeSelected = false;
  bool isAttackOrDefenseSelected = false;

  bool get areStatsValid => isSpeedOrLifeSelected && isAttackOrDefenseSelected;

  void incrementLifeValue() {
    setState(() {
      if (lifeValue == maxStatValue) return;
      lifeValue += 2;
      isSpeedOrLifeSelected = true;
    });
  }

  void decrementLifeValue() {
    setState(() {
      if (lifeValue == minStatValue) return;
      lifeValue -= 2;
      isSpeedOrLifeSelected = true;
    });
  }

  void incrementSpeedValue() {
    setState(() {
      if (speedValue == maxStatValue) return;
      speedValue += 2;
      isSpeedOrLifeSelected = true;
    });
  }

  void decrementSpeedValue() {
    setState(() {
      if (speedValue == minStatValue) return;
      speedValue -= 2;
      isSpeedOrLifeSelected = true;
    });
  }

  void setAttackValueD4() {
    setState(() {
      attackValue = "4 + (1-4)";
      defenseValue = "4 + (1-6)";
      isAttackOrDefenseSelected = true;
    });
  }

  void setAttackValueD6() {
    setState(() {
      attackValue = "4 + (1-6)";
      defenseValue = "4 + (1-4)";
      isAttackOrDefenseSelected = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 110),
      child: Column(
        children: [
          StatRow(
            label: "Vie",
            buttonText: "+2",
            value: lifeValue,
            spaceFromNumberToButton: 150,
            spaceFromWordToNumber: 102,
            onPressed: () {
              decrementSpeedValue();
              incrementLifeValue();
            },
            selected: lifeValue == maxStatValue,
          ),
          StatRow(
            label: "Rapidité",
            buttonText: "+2",
            value: speedValue,
            spaceFromNumberToButton: 150,
            spaceFromWordToNumber: 70,
            onPressed: () {
              decrementLifeValue();
              incrementSpeedValue();
            },
            selected: speedValue == maxStatValue,
          ),
          Row(
            children: [
              StatRow(
                label: "Attaque",
                value: attackValue,
                buttonText: "+D4",
                spaceFromNumberToButton: 18,
                spaceFromWordToNumber: 36,
                onPressed: () {
                  setAttackValueD4();
                },
                selected: attackValue.contains('(1-4)'),
              ),
              SizedBox(width: 20),

              StatActionButton(
                buttonText: '+D6',
                onPressed: () {
                  setAttackValueD6();
                },
                selected: attackValue.contains('(1-6)'),
              ),
            ],
          ),

          Row(
            children: [
              StatRow(
                label: "Défense",
                buttonText: "+D4",
                value: defenseValue,
                spaceFromNumberToButton: 18,
                spaceFromWordToNumber: 36,
                onPressed: () {
                  setAttackValueD6();
                },
                selected: defenseValue.contains('(1-4)'),
              ),
              SizedBox(width: 20),
              StatActionButton(
                buttonText: '+D6',
                onPressed: () {
                  setAttackValueD4();
                },
                selected: defenseValue.contains('(1-6)'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
