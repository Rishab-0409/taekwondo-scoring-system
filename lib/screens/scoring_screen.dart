import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:confetti/confetti.dart';
import '../models/match_data.dart';

class ScoringScreen extends StatefulWidget {
  final String role;
  final String deviceId;
  const ScoringScreen({super.key, required this.role, required this.deviceId});

  @override
  State<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends State<ScoringScreen> {
  late DatabaseReference matchRef;
  late DatabaseReference votesRef;
  MatchData match = MatchData();
  late ConfettiController confettiController;
  List<String> activeVotes = [];

  @override
  void initState() {
    super.initState();
    confettiController = ConfettiController(duration: const Duration(seconds: 3));
    matchRef = FirebaseDatabase.instance.ref('currentMatch');
    votesRef = FirebaseDatabase.instance.ref('votes');

    matchRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          // Update match data from Firebase
          var data = event.snapshot.value as Map;
          match = MatchData(
            blueName: data['blueName'] ?? "Blue",
            redName: data['redName'] ?? "Red",
            blueScore: data['blueScore'] ?? 0,
            redScore: data['redScore'] ?? 0,
            bluePenalties: data['bluePenalties'] ?? 0,
            redPenalties: data['redPenalties'] ?? 0,
            currentRound: data['currentRound'] ?? 1,
            timeLeft: data['timeLeft'] ?? 120,
            isRunning: data['isRunning'] ?? false,
            isBreak: data['isBreak'] ?? false,
          );
        });
      }
    });
  }

  void proposeScore(String corner, int points) {
    if (widget.role != "official") return;
    String voteId = DateTime.now().millisecondsSinceEpoch.toString();
    votesRef.child(voteId).set({
      'corner': corner,
      'points': points,
      'deviceId': widget.deviceId,
      'timestamp': ServerValue.timestamp,
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Vote for $points sent!")));
  }

  void addPenalty(String corner) {
    if (widget.role != "admin") return;
    matchRef.update({
      '${corner}Penalties': (corner == "blue" ? match.bluePenalties : match.redPenalties) + 1,
    });
  }

  void startTimer() {
    if (widget.role != "admin") return;
    matchRef.update({'isRunning': true});
  }

  void pauseTimer() {
    if (widget.role != "admin") return;
    matchRef.update({'isRunning': false});
  }

  void nextRound() {
    if (widget.role != "admin") return;
    // Logic for round change...
    matchRef.update({'currentRound': match.currentRound + 1, 'isBreak': false, 'timeLeft': 120});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Round ${match.currentRound} - ${widget.role.toUpperCase()}")),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Timer
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(15)),
                  child: Text("${match.timeLeft}s", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                ),

                const SizedBox(height: 20),

                // Fighters
                Row(
                  children: [
                    Expanded(child: _buildFighterCard("blue", match.blueName, match.blueScore, match.bluePenalties)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildFighterCard("red", match.redName, match.redScore, match.redPenalties)),
                  ],
                ),

                const SizedBox(height: 30),

                if (widget.role == "official" || widget.role == "admin")
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [1, 2, 3].map((points) => 
                      Column(children: [
                        ElevatedButton(onPressed: () => proposeScore("blue", points), child: Text("+$points Blue")),
                        ElevatedButton(onPressed: () => proposeScore("red", points), child: Text("+$points Red")),
                      ])).toList(),
                  ),

                if (widget.role == "admin")
                  Column(
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(onPressed: startTimer, child: const Text("Start")),
                          ElevatedButton(onPressed: pauseTimer, child: const Text("Pause")),
                          ElevatedButton(onPressed: nextRound, child: const Text("Next Round")),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(onPressed: () => addPenalty("blue"), child: const Text("Blue Penalty")),
                          ElevatedButton(onPressed: () => addPenalty("red"), child: const Text("Red Penalty")),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Align(alignment: Alignment.topCenter, child: ConfettiWidget(confettiController: confettiController)),
        ],
      ),
    );
  }

  Widget _buildFighterCard(String corner, String name, int score, int penalties) {
    return Card(
      color: corner == "blue" ? Colors.blue.shade900 : Colors.red.shade900,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text("$score", style: const TextStyle(fontSize: 48)),
            Text("Penalties: $penalties/5", style: const TextStyle(fontSize: 18, color: Colors.orange)),
          ],
        ),
      ),
    );
  }
}