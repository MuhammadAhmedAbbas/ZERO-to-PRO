import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth_service.dart';
import '../tutorial/tutorial_data.dart';

class ActivityLogPage extends StatefulWidget {
  const ActivityLogPage({super.key});

  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  final AuthService _authService = AuthService();
  final _supabase = Supabase.instance.client;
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

    try {
      // Get completed tutorials from Supabase
      final progressResponse = await _supabase
          .from('user_progress')
          .select()
          .eq('user_id', userId)
          .eq('completed', true)
          .order('completed_at', ascending: false)
          .limit(20);

      // Get completed challenges from Supabase
      final challengesResponse = await _supabase
          .from('challenges')
          .select()
          .eq('user_id', userId)
          .eq('is_completed', true)
          .order('created_at', ascending: false)
          .limit(20);

      List<Map<String, dynamic>> combined = [];

      // Map progress to activity
      for (var p in progressResponse) {
        final tutorialId = p['tutorial_id'] as String;
        final tutorial = tutorialsData.firstWhere(
          (t) => t.id == tutorialId,
          orElse: () => tutorialsData[0], 
        );

        combined.add({
          'type': 'tutorial',
          'title': tutorial.title,
          'subtitle': 'Completed Tutorial',
          'icon': Icons.school,
          'color': Colors.blue,
          'timestamp': DateTime.tryParse(p['completed_at'] ?? '')?.millisecondsSinceEpoch ?? 0,
        });
      }

      // Map challenges to activity
      for (var c in challengesResponse) {
        combined.add({
          'type': 'challenge',
          'title': c['title'],
          'subtitle': 'Completed Challenge',
          'icon': Icons.emoji_events,
          'color': Colors.amber,
          'timestamp': DateTime.tryParse(c['created_at'] ?? '')?.millisecondsSinceEpoch ?? 0,
        });
      }
      
      // Sort combined by timestamp (descending)
      combined.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));

      if (mounted) {
        setState(() {
          _activities = combined;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading activity log: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
                  const SizedBox(height: 16),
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
              padding: const EdgeInsets.all(16),
              itemCount: _activities.length,
              itemBuilder: (context, index) {
                final activity = _activities[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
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
