import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../modules/tutorial/tutorial_categories_page.dart';
import '../modules/progress/progress_screen.dart';
import '../modules/challenges/challenges_screen.dart';
import '../modules/chatbot/chatbot_screen.dart';
import '../modules/profile/profile_screen.dart';
import '../modules/settings/settings_screen.dart';
import '../theme_provider.dart';

import 'package:hive_flutter/hive_flutter.dart';
import '../modules/profile/profile_model.dart';

class HomePage extends StatelessWidget {
  final String username;

  const HomePage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    // We can now rely on the global theme for colors
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'ZERO TO PRO',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: primaryColor,
            letterSpacing: 1.5,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.transparent, // Glass effect below
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.shield_moon, color: primaryColor), // Replaced generic theme icon with shield
            onPressed: () {
              // Optional: Keep theme toggle or maybe show notifications
               ThemeProvider().toggleTheme();
            },
          ),
        ],
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: backgroundColor.withOpacity(0.5)),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Gradient Elements
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [primaryColor.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.withOpacity(0.1), Colors.transparent],
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 100, 20, 20), // Top padding for extended app bar
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // User greeting card (Glassmorphism)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primaryColor.withOpacity(0.3)),
                      gradient: LinearGradient(
                        colors: [
                          cardColor.withOpacity(0.8), 
                          cardColor.withOpacity(0.5)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                         BoxShadow(
                          color: primaryColor.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: -5,
                         )
                      ]
                    ),
                    padding: const EdgeInsets.all(20),
                    child: ValueListenableBuilder(
                      valueListenable: Hive.box<ProfileModel>('user_profile_box').listenable(),
                      builder: (context, Box<ProfileModel> box, _) {
                        final profile = box.get('current_user');
                        final displayName = profile?.name.isNotEmpty == true ? profile!.name : 'Player';
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'STATUS: ONLINE',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 10,
                                        color: primaryColor,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      displayName.toUpperCase(),
                                      style: GoogleFonts.montserrat(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: primaryColor),
                                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.5), blurRadius: 10)]
                                  ),
                                  child: CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.black,
                                    backgroundImage: profile?.photo != null ? NetworkImage(profile!.photo!) : null,
                                    child: profile?.photo == null ? Icon(Icons.person, color: primaryColor) : null,
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 15),
                            Divider(color: Colors.white.withOpacity(0.1)),
                             const SizedBox(height: 10),
                            Text(
                              "\"IMPROVE YOUR STATS.\"",
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                color: textColor.withOpacity(0.7),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        );
                      }
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section title
                  Text(
                    'MODULES',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Main Buttons Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    childAspectRatio: 1.1,
                    children: [
                      buildMenuButton(
                        context: context,
                        icon: Icons.school_outlined,
                        title: "TUTORIALS",
                        subtitle: "Skill Database",
                        color: Colors.cyanAccent,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TutorialCategoriesPage())),
                      ),
                      buildMenuButton(
                        context: context,
                        icon: Icons.psychology_outlined,
                        title: "AI COACH",
                        subtitle: "Tactical Analysis",
                        color: Colors.purpleAccent,
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen())),
                      ),
                      buildMenuButton(
                        context: context,
                        icon: Icons.bar_chart_outlined,
                        title: "PROGRESS",
                        subtitle: "Performance Data",
                         color: Colors.orangeAccent,
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressScreen())),
                      ),
                      buildMenuButton(
                        context: context,
                        icon: Icons.flag_outlined,
                        title: "CHALLENGES",
                        subtitle: "Skill Tests",
                         color: Colors.redAccent,
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChallengesScreen())),
                      ),
                      buildMenuButton(
                        context: context,
                        icon: Icons.person_outline,
                        title: "PROFILE",
                        subtitle: "Operative Data",
                         color: primaryColor,
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                      ),
                      buildMenuButton(
                        context: context,
                        icon: Icons.settings_outlined,
                        title: "SETTINGS",
                        subtitle: "System Config",
                         color: Colors.grey,
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Quick stats section
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cardColor.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QUICK STATS',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(context, 'TUTORIALS', '12', Colors.cyanAccent),
                            _buildStatItem(context, 'STREAK', '5 DAYS', Colors.orangeAccent),
                            _buildStatItem(context, 'POINTS', '450', primaryColor),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
            shadows: [Shadow(color: color.withOpacity(0.5), blurRadius: 10)]
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 10,
            color: Colors.grey,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget buildMenuButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    // Glassmorphism Button
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withOpacity(0.6),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: color.withOpacity(0.3)),
              boxShadow: [
                 BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(5, 5),
                 )
              ]
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container( // Icon glow
                   padding: const EdgeInsets.all(8),
                   decoration: BoxDecoration(
                     color: color.withOpacity(0.1),
                     shape: BoxShape.circle,
                   ),
                   child: Icon(icon, size: 28, color: color),
                ),
                const Spacer(),
                Text(
                  title,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.openSans(
                    fontSize: 10,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
