import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'challenge_repository.dart';
import 'challenge_model.dart';
import '../profile/profile_service.dart';
import '../ar/ar_training_screen.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen>
    with SingleTickerProviderStateMixin {
  final ChallengeRepository _challengeRepository = ChallengeRepository();
  final ProfileService _profileService = ProfileService();
  late TabController _tabController;
  
  List<ChallengeModel> _dailyChallenges = [];
  List<ChallengeModel> _weeklyChallenges = [];
  int _userLevel = 1;
  bool _isLoading = true;
  String? _errorMessage;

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
    if (!mounted) return;
    
    // Check connectivity for Snackbar check
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Working offline - showing last saved data")),
            );
        }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final daily = await _challengeRepository.getDailyChallenges();
      final weekly = await _challengeRepository.getWeeklyChallenges();
      // Profile service might fail if offline and not cached logic implemented there separately
      // For now we wrap in try/catch independently or assume profile is cached elsewhere (it's not part of this task, but we should handle it gracefully)
      
      int userLevel = 1;
      try {
           final user = await _profileService.getUser();
           userLevel = user?.level ?? 1;
      } catch (e) {
          print("Profile fetch failed (likely offline): $e");
          // Keep default if fail
      }

      if (mounted) {
        setState(() {
          _dailyChallenges = daily;
          _weeklyChallenges = weekly;
          _userLevel = userLevel;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Error: ${e.toString()}";
        });
        print("Error loading challenges: $e");
      }
    }
  }

  Future<void> _refreshChallenges() async {
    await _loadChallenges();
  }

  Future<void> _markComplete(ChallengeModel challenge) async {
    if (challenge.id == null) return;
    try {
      await _challengeRepository.markCompleted(challenge.id!);
      await _profileService.addXP(challenge.rewardPoints);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Challenge Completed! Rewards added.")),
        );
      }
      _loadChallenges(); 
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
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
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: "Daily"),
            Tab(text: "Weekly"),
          ],
        ),
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.orange),
                      const SizedBox(height: 16),
                      Text(_errorMessage!, style: GoogleFonts.poppins()),
                      TextButton(onPressed: _loadChallenges, child: const Text("Retry"))
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildChallengeList(_dailyChallenges, "Daily"),
                    _buildChallengeList(_weeklyChallenges, "Weekly"),
                  ],
                ),
    );
  }

  Widget _buildChallengeList(List<ChallengeModel> challenges, String type) {
    if (challenges.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              "No $type challenges available.",
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey.shade600),
            ),
             const SizedBox(height: 16),
             ElevatedButton(
               onPressed: _refreshChallenges,
               child: const Text("Refresh"),
             )
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshChallenges,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: challenges.length,
        itemBuilder: (context, index) {
          return _buildChallengeCard(challenges[index]);
        },
      ),
    );
  }

  Widget _buildChallengeCard(ChallengeModel challenge) {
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                    Row(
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
                              Text(challenge.title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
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
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (challenge.isCompleted)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Text("Completed", style: GoogleFonts.poppins(color: Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: _challengeRepository.isChallengeInProgress(challenge.title) 
                                ? null 
                                : () {
                                   setState(() {
                                       _challengeRepository.setChallengeInProgress(challenge.title);
                                   });
                                   if (challenge.category == 'AR') {
                                     Navigator.push(
                                       context,
                                       MaterialPageRoute(builder: (context) => const ARTrainingScreen()),
                                     );
                                   } 
                                   // Note: No snackbar needed if the text updates immediately, but we can keep it if desired.
                                },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: Text(
                                _challengeRepository.isChallengeInProgress(challenge.title) 
                                    ? "In Progress" 
                                    : "Start Challenge", 
                                style: GoogleFonts.poppins(fontSize: 12)
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => _markComplete(challenge),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.green.shade700,
                              side: BorderSide(color: Colors.green.shade700),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: Text("Mark Done", style: GoogleFonts.poppins(fontSize: 12)),
                          ),
                        ],
                      )
                  ],
                ),
              ),
            ),
          if (isLocked)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.5),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text("Level ${challenge.targetLevel} Required", style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
