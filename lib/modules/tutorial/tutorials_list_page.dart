import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tutorial_data.dart';
import 'tutorial_detail_page.dart';

class TutorialsListPage extends StatelessWidget {
  final String category;

  const TutorialsListPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    // Filter tutorials by selected category
    final filtered = tutorialsData
        .where((t) => t.category.toLowerCase() == category.toLowerCase())
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$category Tutorials",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade800,
        elevation: 0,
      ),
      backgroundColor: Colors.green.shade50,

      // If no tutorials found
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline,
                      size: 64, color: Colors.green.shade300),
                  const SizedBox(height: 16),
                  Text(
                    "No tutorials available for $category",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            )
          :

          // Tutorials list
          ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final tutorial = filtered[index];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Colors.green.shade200,
                      width: 1,
                    ),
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
                          colors: [
                            Colors.green.shade700,
                            Colors.green.shade600
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.sports_soccer,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      tutorial.title,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade900,
                      ),
                    ),
                    subtitle: Text(
                      "${tutorial.steps.length} steps",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.green.shade600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.green.shade700,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TutorialDetailPage(tutorial: tutorial),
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
