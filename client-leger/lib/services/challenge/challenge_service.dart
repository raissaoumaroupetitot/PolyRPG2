import 'dart:math';
import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/models/challenge.dart';
import 'package:client_leger/utils/constants/challenges/challenges-list.dart';

const int SIZE_SMALL_MAP = 10;
const int SIZE_MEDIUM_MAP = 15;
const int SIZE_LARGE_MAP = 20;

class ChallengeService {
  static Challenge assignRandomChallenge({
    List<List<int>>? tiles,
    int? dimension,
  }) {
    final Random _random = Random();
    final doors = findTotalDoors(tiles ?? [[]]);
    final maxIndex = doors > 0
        ? ChallengesConstants.challenges.length
        : ChallengesConstants.challenges.length - 1;
    final randomIndex = _random.nextInt(maxIndex);

    // Create a copy of the challenge
    Challenge challenge = ChallengesConstants.challenges[randomIndex];

    // Apply scaling if available
    final scaling = _getChallengeScaling(randomIndex, dimension);
    if (scaling != null) {
      challenge = Challenge(
        id: challenge.id,
        key: challenge.key,
        title: challenge.title,
        description: challenge.description,
        goal: scaling.goal ?? challenge.goal,
        reward: scaling.reward ?? challenge.reward,
      );
    }

    return challenge;
  }

  /// Gets challenge scaling configuration based on challenge index and dimension
  static ChallengeScaling? _getChallengeScaling(
    int challengeIndex,
    int? dimension,
  ) {
    if (dimension == null) return null;

    // Scaling map for different challenges and map sizes
    final scalingMap = <int, Map<int, ChallengeScaling>>{
      0: {
        SIZE_SMALL_MAP: ChallengeScaling(goal: 5, reward: 50),
        SIZE_MEDIUM_MAP: ChallengeScaling(goal: 10, reward: 100),
        SIZE_LARGE_MAP: ChallengeScaling(goal: 15, reward: 150),
      },
      2: {
        SIZE_SMALL_MAP: ChallengeScaling(goal: 1, reward: 50),
        SIZE_MEDIUM_MAP: ChallengeScaling(goal: 2, reward: 100),
        SIZE_LARGE_MAP: ChallengeScaling(goal: 2, reward: 100),
      },
    };

    return scalingMap[challengeIndex]?[dimension];
  }

  /// Finds the total number of doors in the grid
  static int findTotalDoors(List<List<int>> grid) {
    return countTiles((tile) => tile > 4, grid);
  }

  /// Counts tiles that match a given condition
  static int countTiles(
    bool Function(int tile) condition,
    List<List<int>> grid,
  ) {
    int count = 0;
    for (final row in grid) {
      for (final tile in row) {
        if (condition(tile)) {
          count++;
        }
      }
    }
    return count;
  }

  static int getChallengeValue(Player? player) {
    final challenge = player?.assignedChallenge;
    final challengeId = challenge?.id;

    switch (challengeId) {
      case 0:
        final uniquePositions = player?.positionHistory.toSet().length ?? 0;
        final goal = challenge?.goal ?? 0;
        return uniquePositions > goal ? goal : uniquePositions;

      case 1:
        final evasions = player?.postGameStats?["evasions"] ?? 0;
        final goal = challenge?.goal ?? 0;
        return evasions > goal ? goal : evasions;

      case 2:
        final itemsCount = player?.collectedItems.length ?? 0;
        final goal = challenge?.goal ?? 0;
        return itemsCount > goal ? goal : itemsCount;

      case 3:
        final victories = player?.postGameStats?["victories"] ?? 0;
        final goal = challenge?.goal ?? 0;
        return victories > goal ? goal : victories;

      case 4:
        // TODO: Replace with actual door interaction count
        final doorCount = 0; // player?.postGameStats?["doorsInteracted"] ?? 0;
        final goal = challenge?.goal ?? 0;
        return doorCount > goal ? goal : doorCount;

      default:
        return 0;
    }
  }

  static bool isChallengeSuccess(Player? player) {
    if (player?.assignedChallenge == null) return false;
    return getChallengeValue(player) >= (player?.assignedChallenge?.goal ?? 1);
  }
}

/// Helper class to store challenge scaling parameters
class ChallengeScaling {
  final int? goal;
  final int? reward;

  const ChallengeScaling({this.goal, this.reward});
}
