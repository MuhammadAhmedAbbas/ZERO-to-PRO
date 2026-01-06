import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tutorials_list_page.dart';

class TutorialCategoriesPage extends StatelessWidget {
  const TutorialCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ["Passing", "Shooting", "Dribbling", "Fitness"];
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "TUTORIAL CATEGORIES",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: primaryColor,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [primaryColor.withOpacity(0.05), theme.scaffoldBackgroundColor],
            radius: 1.5,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 20),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final icons = [
              Icons.sports_soccer,
              Icons.sports_football,
              Icons.directions_run,
              Icons.favorite_border,
            ];

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: theme.cardColor.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: primaryColor.withOpacity(0.5)),
                  ),
                  child: Icon(icons[index], color: primaryColor, size: 28),
                ),
                title: Text(
                  categories[index].toUpperCase(),
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: 1,
                  ),
                ),
                subtitle: Text(
                  "Master ${categories[index].toLowerCase()} techniques",
                  style: GoogleFonts.openSans(
                    fontSize: 12,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  color: primaryColor,
                  size: 16,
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
      ),
    );
  }
}
