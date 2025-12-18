import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'progress_model.dart';
import 'progress_service.dart';
import 'badge_model.dart';
import '../../services/auth_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final ProgressService _progressService = ProgressService();
  List<ProgressModel> _progressList = [];
  Map<String, dynamic> _userStats = {};
  List<BadgeModel> _badges = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Parallel fetch for speed
      final results = await Future.wait([
        _progressService.getProgress(),
        _progressService.getUserStats(),
        _progressService.getBadges(),
      ]);

      if (mounted) {
        setState(() {
          _progressList = results[0] as List<ProgressModel>;
          _userStats = results[1] as Map<String, dynamic>;
          _badges = results[2] as List<BadgeModel>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Failed to load progress. Please check your connection.";
        });
        print("Error loading progress data: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               const Icon(Icons.error_outline, size: 48, color: Colors.red),
               const SizedBox(height: 16),
               Text(_errorMessage!, style: GoogleFonts.poppins()),
               const SizedBox(height: 16),
               ElevatedButton(
                 onPressed: _loadData,
                 child: const Text("Retry"),
               )
            ],
          ),
        )
      );
    }

    final int currentStreak = _userStats['currentStreak'] ?? 0;
    // Calculate overall progress from list
    double overallPercent = 0;
    if (_progressList.isNotEmpty) {
       double totalP = _progressList.fold(0, (sum, p) => sum + p.percentage);
       overallPercent = totalP / _progressList.length;
    }

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text("My Progress", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade800,
        elevation: 0,
      ),
<<<<<<< HEAD
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Summary Card (Streak & Overall)
            _buildSummaryCard(currentStreak, overallPercent),
            const SizedBox(height: 20),

            // 2. Skill-wise Progress
            // 2. Skill-wise Progress
            Text("Skill Progress", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            Column(children: _progressList.map((p) => _buildSkillProgressBar(p)).toList()),
            const SizedBox(height: 20),

            // 3. Difficulty Levels
            // 3. Difficulty Levels
            Text("Difficulty Levels", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            _buildDifficultySection(),
            const SizedBox(height: 20),
            
            // 4. AR Stats
            // 4. AR Stats
            Text("AR Practice Stats", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            _buildARStatsGrid(),
            const SizedBox(height: 20),

            // 6. Badges
            // 6. Badges
            Text("Badges & Achievements", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            _buildBadgesGrid(),
            const SizedBox(height: 40),
          ],
=======
      backgroundColor: Colors.green.shade50,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(), // Allow refresh even if empty
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Summary Card (Streak & Overall)
              _buildSummaryCard(currentStreak, overallPercent),
              const SizedBox(height: 20),

              // 2. Skill-wise Progress
              Text("Skill Progress", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (_progressList.isEmpty)
                 const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No progress data yet.")))
              else
                 Column(children: _progressList.map((p) => _buildSkillProgressBar(p)).toList()),
              const SizedBox(height: 20),

              // 3. Difficulty Levels
              Text("Difficulty Levels", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildDifficultySection(),
              const SizedBox(height: 20),
              
              // 4. AR Stats
              Text("AR Practice Stats", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildARStatsGrid(),
              const SizedBox(height: 20),

              // 6. Badges
              Text("Badges & Achievements", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildBadgesGrid(),
              const SizedBox(height: 40),
            ],
          ),
>>>>>>> c96ed2b (Initial commit: Added Flutter AR Football Training App)
        ),
      ),
    );
  }

  Widget _buildSummaryCard(int streak, double overallPercent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.green.shade800, Colors.green.shade600]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Icon(Icons.local_fire_department, color: Colors.orange, size: 40),
              const SizedBox(height: 8),
              Text("$streak Days", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              Text("Current Streak", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
            ],
          ),
          Container(width: 1, height: 50, color: Colors.white24),
          Column(
            children: [
              Text("${overallPercent.toInt()}%", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32)),
              Text("Overall Completion", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillProgressBar(ProgressModel p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(p.category, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
              Text("${p.percentage.toInt()}%", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: p.percentage / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation(Colors.green.shade600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultySection() {
     // Mock aggregation for display
     // In real app, sum these up from _progressList or dedicated query
     int beginnerTotal = 0; 
     int interTotal = 0;
     int advTotal = 0;
     
     for (var p in _progressList) {
       beginnerTotal += p.beginnerCompleted;
       interTotal += p.intermediateCompleted;
       advTotal += p.advancedCompleted;
     }

     return Row(
       children: [
         _buildDiffCard("Beginner", "$beginnerTotal / 20", true),
         const SizedBox(width: 10),
         _buildDiffCard("Intermediate", "$interTotal / 20", beginnerTotal >= 10), // Example unlock
         const SizedBox(width: 10),
         _buildDiffCard("Advanced", "$advTotal / 20", interTotal >= 10),
       ],
     );
  }

  Widget _buildDiffCard(String title, String count, bool unlocked) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: unlocked 
              ? (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1A2C24) : Colors.white) 
              : (Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade900 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: unlocked 
              ? (Theme.of(context).brightness == Brightness.dark ? Colors.green.withOpacity(0.3) : Colors.green.shade200) 
              : Colors.transparent),
        ),
        child: Column(
          children: [
            Icon(unlocked ? Icons.lock_open : Icons.lock, color: unlocked ? Colors.green : Colors.grey),
            const SizedBox(height: 8),
            Text(title, style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                fontSize: 12, 
                color: unlocked ? (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black) : Colors.grey
            )),
            Text(count, style: GoogleFonts.poppins(fontSize: 12, color: unlocked ? (Theme.of(context).brightness == Brightness.dark ? Colors.greenAccent : Colors.green.shade700) : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildARStatsGrid() {
     return GridView.count(
       crossAxisCount: 3,
       shrinkWrap: true,
       physics: const NeverScrollableScrollPhysics(),
       childAspectRatio: 1.2,
       crossAxisSpacing: 10,
       mainAxisSpacing: 10,
       children: [
         _buildStatBox("Sessions", "${_userStats['totalARSessions'] ?? 0}"),
         _buildStatBox("Best Score", "${_userStats['bestARScore'] ?? 0}%"),
         _buildStatBox("Time", "${_userStats['totalARTime'] ?? 0}m"),
       ],
     );
  }

  Widget _buildStatBox(String label, String value) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
        border: isDarkMode ? Border.all(color: Colors.green.withOpacity(0.3)) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: isDarkMode ? Colors.greenAccent : Colors.green.shade800)),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBadgesGrid() {
    if (_badges.isEmpty) {
      return Center(child: Text("Keep training to unlock badges!", style: GoogleFonts.poppins(color: Colors.grey)));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, 
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _badges.length,
      itemBuilder: (context, index) {
        final b = _badges[index];
        return Column(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.amber.shade100,
              child: const Icon(Icons.emoji_events, color: Colors.amber, size: 30), // Placeholder for image asset
            ),
            const SizedBox(height: 4),
            Text(b.name, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
          ],
        );
      },
    );
  }
}






