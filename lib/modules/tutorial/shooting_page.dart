import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class ShootingPage extends StatelessWidget {
  const ShootingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade800,
        title: Text("Shooting Tutorials", style: GoogleFonts.poppins()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildTutorialCard(
            "Power Shot",
            "Learn how to generate maximum power using your hips, body angle, and follow-through.",
            "https://youtu.be/1smrrp3U5ew",
          ),
          buildTutorialCard(
            "Finesse Shot",
            "Bend the ball into the corners using controlled technique. Perfect for curling shots like Messi.",
            "https://youtu.be/KYYyRxtJw0E",
          ),
          buildTutorialCard(
            "Low Driven Shot",
            "Shoot fast, accurate, and low. Ideal for finishing near the goalkeeper with precision.",
            "https://youtu.be/5G8J9N6pks0",
          ),
          buildTutorialCard(
            "Chip Shot",
            "A classy finish to lift the ball over the goalkeeper using timing and light touch.",
            "https://youtu.be/Nw9A6iYG3Pa",
          ),
          buildTutorialCard(
            "Trivela Shot",
            "Use the outside of your boot to curve the ball — famously mastered by Ricardo Quaresma.",
            "https://youtu.be/z8xKP7uJ5jo",
          ),
        ],
      ),
    );
  }
}

Widget buildTutorialCard(String title, String description, String youtubeUrl) {
  return Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.green.shade800,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          description,
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            ElevatedButton(
              onPressed: () async {
                final Uri url = Uri.parse(youtubeUrl);
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade800,
              ),
              child: const Text("Watch Tutorial"),
            ),

            const SizedBox(width: 10),

            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.green.shade800),
              ),
              child: Text(
                "Slow Motion",
                style: TextStyle(color: Colors.green.shade800),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
