import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_database/firebase_database.dart';
import 'scoring_screen.dart';

const double MAT_LAT = 19.0760; // Mumbai - Change to your venue
const double MAT_LNG = 72.8777;
const double MAX_DISTANCE = 20.0; // meters

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  final String deviceId = DateTime.now().millisecondsSinceEpoch.toString();

  Future<bool> isWithinRange() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return false;

    Position position = await Geolocator.getCurrentPosition();
    double distance = Geolocator.distanceBetween(
      position.latitude, position.longitude, MAT_LAT, MAT_LNG);
    return distance <= MAX_DISTANCE;
  }

  Future<void> joinMatch(String role) async {
    if (role != "spectator") {
      bool inRange = await isWithinRange();
      if (!inRange) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ You must be within 20 meters of the mat!"))
        );
        return;
      }
    }

    // Check active devices limit
    final ref = FirebaseDatabase.instance.ref('activeDevices');
    final snapshot = await ref.get();
    int activeCount = snapshot.children.where((e) => 
      e.value is Map && (e.value as Map)['role'] != 'spectator').length;

    if (activeCount >= 5 && role != "spectator") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Maximum 5 Officials + Admin reached!"))
      );
      return;
    }

    await FirebaseDatabase.instance.ref('activeDevices/$deviceId').set({
      'role': role,
      'timestamp': ServerValue.timestamp,
    });

    if (mounted) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => ScoringScreen(role: role, deviceId: deviceId),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TKD Nexus - SkillX"), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Select Your Role", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size(280, 70)),
              onPressed: () => joinMatch("admin"),
              child: const Text("👑 ADMIN", style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(280, 70)),
              onPressed: () => joinMatch("official"),
              child: const Text("🏅 OFFICIAL", style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, minimumSize: const Size(280, 70)),
              onPressed: () => joinMatch("spectator"),
              child: const Text("👀 SPECTATOR", style: TextStyle(fontSize: 22)),
            ),
          ],
        ),
      ),
    );
  }
}