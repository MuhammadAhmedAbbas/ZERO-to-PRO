import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/db_helper.dart';
import '../../services/auth_service.dart';
import '../tutorial/tutorial_data.dart';

class ActivityLogPage extends StatefulWidget {
  const ActivityLogPage({super.key});

  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _activities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    final userId = _authService.currentUserId;
    if (userId == null) return;

    final db = await _dbHelper.db;

    // Get completed tutorials
    final progress = await db.query(
      'user_progress',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    // Get completed challenges
    final challenges = await db.query(
      'challenges',
      where: 'userId = ? AND isCompleted = 1',
      whereArgs: [userId],
    );

    List<Map<String, dynamic>> combined = [];

    // Map progress to activity
    for (var p in progress) {
      final tutorialId = p['tutorialId'] as String;
      final tutorial = tutorialsData.firstWhere(
        (t) => t.id == tutorialId,
        orElse: () => tutorialsData[0], // Fallback
      );

      combined.add({
        'type': 'tutorial',
        'title': tutorial.title,
        'subtitle': 'Completed Tutorial',
        'icon': Icons.school,
        'color': Colors.blue,
        // Using a timestamp would be better, but for now we just list them
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }

    // Map challenges to activity
    for (var c in challenges) {
      combined.add({
        'type': 'challenge',
        'title': c['title'],
        'subtitle': 'Completed Challenge',
        'icon': Icons.emoji_events,
        'color': Colors.amber,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }

    setState(() {
      _activities = combined;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Activity Log", style: GoogleFonts.poppins()),
        backgroundColor: Colors.green.shade800,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _activities.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No activity yet",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _activities.length,
              itemBuilder: (context, index) {
                final activity = _activities[index];
                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (activity['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        activity['icon'] as IconData,
                        color: activity['color'] as Color,
                      ),
                    ),
                    title: Text(
                      activity['title'] as String,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      activity['subtitle'] as String,
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
