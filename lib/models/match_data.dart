class MatchData {
  String blueName;
  String redName;
  int blueScore;
  int redScore;
  int bluePenalties;
  int redPenalties;
  int currentRound;
  int timeLeft;
  bool isRunning;
  bool isBreak;
  String winner;
  Map<String, List<int>> roundScores;

  MatchData({
    this.blueName = "Blue",
    this.redName = "Red",
    this.blueScore = 0,
    this.redScore = 0,
    this.bluePenalties = 0,
    this.redPenalties = 0,
    this.currentRound = 1,
    this.timeLeft = 120,
    this.isRunning = false,
    this.isBreak = false,
    this.winner = "",
    Map<String, List<int>>? roundScores,
  }) : roundScores = roundScores ?? {
    "1": [0, 0],
    "2": [0, 0],
    "3": [0, 0],
  };
}