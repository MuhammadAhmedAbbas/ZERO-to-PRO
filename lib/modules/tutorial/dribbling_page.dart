import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DribblingPage extends StatelessWidget {
  const DribblingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dribbling Skills"),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          tutorialTile("Step Over Move"),
          tutorialTile("Body Feint"),
          tutorialTile("Ball Control Drills"),
          tutorialTile("Speed Dribbling"),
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
