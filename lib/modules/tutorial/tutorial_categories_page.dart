import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tutorials_list_page.dart';

class TutorialCategoriesPage extends StatelessWidget {
  const TutorialCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ["Passing", "Shooting", "Dribbling", "Fitness"];
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tutorial Categories",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade800,
        elevation: 0,
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final icons = [
            Icons.sports_soccer,
            Icons.sports_football,
            Icons.directions_run,
            Icons.favorite_border,
          ];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 10),
            elevation: 4,
            color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                  color: isDarkMode ? Colors.green.withOpacity(0.3) : Colors.green.shade200, 
                  width: 1),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade700, Colors.green.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icons[index], color: Colors.white, size: 28),
              ),
              title: Text(
                categories[index],
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.green.shade900,
                ),
              ),
              subtitle: Text(
                "Master ${categories[index].toLowerCase()} techniques",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDarkMode ? Colors.white70 : Colors.green.shade600,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: isDarkMode ? Colors.greenAccent : Colors.green.shade700,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TutorialsListPage(category: categories[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
