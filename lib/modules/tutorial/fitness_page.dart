import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FitnessPage extends StatelessWidget {
  const FitnessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Football Fitness Training"),
        backgroundColor: Colors.red,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          tutorialTile("Endurance Training"),
          tutorialTile("Agility Drills"),
          tutorialTile("Strength Training"),
          tutorialTile("Warm-up & Cool-down"),
        ],
      ),
    );
  }
}

Widget tutorialTile(String title) {
  return Container(
    margin: EdgeInsets.only(bottom: 15),
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
    ),
    child: Text(
      title,
      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
    ),
  );
}
