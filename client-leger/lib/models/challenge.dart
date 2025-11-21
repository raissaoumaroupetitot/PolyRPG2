class Challenge {
  final int id;
  final ChallengeKey key;
  final String title;
  final String description;
  final int goal;
  final int reward;

  Challenge({
    required this.id,
    required this.key,
    required this.title,
    required this.description,
    required this.goal,
    required this.reward,
  });
}

enum ChallengeKey {
  visitedTiles('explorer'),
  evasions('strategicRetreat'),
  items('relicHunter'),
  wins('spilledBlood'),
  doorsInteracted('doorMaster');

  final String value;
  const ChallengeKey(this.value);
}