import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'challenge_model.dart';
import 'challenge_service.dart';
import '../profile/profile_service.dart';
import '../profile/profile_model.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen>
    with SingleTickerProviderStateMixin {
  final ChallengeService _challengeService = ChallengeService();
  final ProfileService _profileService = ProfileService();
  List<ChallengeModel> _dailyChallenges = [];
  List<ChallengeModel> _weeklyChallenges = [];
  int _userLevel = 1;
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadChallenges();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadChallenges() async {
    setState(() => _isLoading = true);
    try {
      final daily = await _challengeService.getDailyChallenges();
      final weekly = await _challengeService.getWeeklyChallenges();
      final user = await _profileService.getUser();
      setState(() {
        _dailyChallenges = daily;
        _weeklyChallenges = weekly;
        _userLevel = user?.level ?? 1;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading challenges: $e');
    }
  }

  Future<void> _markAsDone(ChallengeModel challenge) async {
    if (challenge.id != null) {
      await _challengeService.markCompleted(challenge.id!);
      await _profileService.addXP(challenge.rewardPoints);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Challenge completed! +${challenge.rewardPoints} XP',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green.shade700,
          duration: const Duration(seconds: 2),
        ),
      );
      _loadChallenges();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Challenges",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade800,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
          ],
        ),
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildChallengesList(_dailyChallenges),
                _buildChallengesList(_weeklyChallenges),
              ],
            ),
    );
  }

  Widget _buildChallengesList(List<ChallengeModel> challenges) {
    if (challenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_outlined, size: 64, color: Colors.green.shade300),
            const SizedBox(height: 16),
            Text("No challenges available", style: GoogleFonts.poppins(fontSize: 18, color: Colors.green.shade600)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadChallenges,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: challenges.length,
        itemBuilder: (context, index) => _buildChallengeCard(challenges[index]),
      ),
    );
  }

  Widget _buildChallengeCard(ChallengeModel challenge) {
    // Determine icon and color based on category/type
    IconData iconData = Icons.emoji_events;
    Color iconColor = Colors.green.shade700;
    
    if (challenge.category == 'AR') {
      iconData = Icons.view_in_ar;
      iconColor = Colors.purple.shade600;
    } else if (challenge.category == 'Passing') {
      iconData = Icons.sports_soccer;
    } else if (challenge.type == 'weekly') {
      iconData = Icons.star;
      iconColor = Colors.amber.shade700;
    }

    // Check if locked
    bool isLocked = false;
    if (challenge.targetLevel != null && challenge.targetLevel! > _userLevel) {
      isLocked = true;
    }

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: isLocked ? 1 : 3,
      color: isLocked 
          ? (isDarkMode ? Colors.grey.shade900 : Colors.grey.shade200)
          : (isDarkMode ? const Color(0xFF1A2C24) : null), // null defaults to card theme, but let's be explicit if needed or let theme handle it.
      // Actually standard Card defaults to white in Light, and Surface in Dark if configured.
      // But we want our custom green.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isDarkMode && !isLocked ? BorderSide(color: Colors.green.withOpacity(0.3)) : BorderSide.none,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Opacity(
              opacity: isLocked ? 0.5 : 1.0,
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(iconData, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(challenge.title, style: GoogleFonts.poppins(
                       fontWeight: FontWeight.bold, 
                       fontSize: 16,
                       color: isDarkMode ? Colors.white : Colors.black
                   )),
                   const SizedBox(height: 4),
                   Text(challenge.description, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 13)),
                   const SizedBox(height: 8),
                   Row(
                     children: [
                       Icon(Icons.bolt, size: 16, color: Colors.amber.shade800),
                       Text("${challenge.rewardPoints} XP", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.amber.shade900)),
                       if (challenge.timeLimit != null) ...[
                         const SizedBox(width: 10),
                         Icon(Icons.timer, size: 16, color: Colors.blue.shade700),
                         Text("${(challenge.timeLimit! / 60).toStringAsFixed(0)} mins", style: GoogleFonts.poppins(fontSize: 12, color: Colors.blue.shade800)),
                       ]
                     ],
                   )
                ],
              ),
            ),
            if (challenge.isCompleted)
              const Icon(Icons.check_circle, color: Colors.green, size: 30)
            else
              Column(
                children: [
                   ElevatedButton(
                    onPressed: () {
                      if (challenge.category == 'AR') {
                         showDialog(
                           context: context, 
                           builder: (c) => AlertDialog(
                             title: const Text("AR Module"),
                             content: const Text("Navigating to AR Practice Mode... (Mock)"),
                             actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK"))]
                           )
                         );
                      } else {
                         // Navigate to Tutorial
                         // Find tutorial ID based on category? roughly navigating to first tutorial of that category for now
                         // In a real app, challenge would have `associatedTutorialId`.
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Starting Challenge: Navigating to related tutorial...")));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: const Size(0, 0)
                    ),
                    child: Text("Start", style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _markAsDone(challenge),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green.shade700,
                      side: BorderSide(color: Colors.green.shade700),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      minimumSize: const Size(0, 0)
                    ),
                    child: Text("Done", style: GoogleFonts.poppins(fontSize: 12)),
                  ),
                ],
              )
          ],
                ),
              ),
            ),

          if (isLocked)
            Positioned.fill(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Level ${challenge.targetLevel} Required",
                        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


