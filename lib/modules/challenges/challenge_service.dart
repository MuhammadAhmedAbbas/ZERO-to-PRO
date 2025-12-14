import 'package:supabase_flutter/supabase_flutter.dart';
import 'challenge_model.dart';
import '../../services/auth_service.dart';

class ChallengeService {
  final AuthService _authService = AuthService();
  final _supabase = Supabase.instance.client;

  Future<List<ChallengeModel>> getDailyChallenges() async {
    final userId = _authService.currentUserId;
    print("ChallengeService: getDailyChallenges called. UserId: $userId");
    
    if (userId == null) {
      print("ChallengeService: UserId is null, returning empty list.");
      return [];
    }

    try {
      final now = DateTime.now();
      
      print("ChallengeService: Querying Supabase for daily challenges...");
      // Fetch existing daily challenges for user
      final response = await _supabase
          .from('challenges')
          .select()
          .eq('user_id', userId)
          .eq('type', 'daily');

      print("ChallengeService: Supabase response length: ${(response as List).length}");
      final List<dynamic> data = response as List<dynamic>;
      bool needsGeneration = false;

      if (data.isEmpty) {
        print("ChallengeService: No challenges found. Flagging for generation.");
        needsGeneration = true;
      } else {
        final firstChallenge = data.first;
        print("ChallengeService: First challenge: $firstChallenge");
        final createdAtStr = firstChallenge['created_at'] as String?;
        
        if (createdAtStr != null) {
           final lastCreated = DateTime.parse(createdAtStr);
           print("ChallengeService: Last created: $lastCreated, Now: $now");
           if (lastCreated.day != now.day || lastCreated.month != now.month || lastCreated.year != now.year) {
             print("ChallengeService: Challenges are old. Deleting old ones...");
             await _supabase.from('challenges').delete().eq('user_id', userId).eq('type', 'daily');
             needsGeneration = true;
           }
        } else {
           print("ChallengeService: createdAt is null. Regenerating.");
           needsGeneration = true;
        }
      }

      if (needsGeneration) {
        print("ChallengeService: Generating new daily challenges...");
        await _generateDailyChallenges(userId);
        // Fetch again
        final newResponse = await _supabase
            .from('challenges')
            .select()
            .eq('user_id', userId)
            .eq('type', 'daily');
        print("ChallengeService: New challenges fetched: ${(newResponse as List).length}");
        return (newResponse as List).map((m) => ChallengeModel.fromMap(m)).toList();
      }

      return data.map((m) => ChallengeModel.fromMap(m)).toList();
    } catch (e) {
      print("ChallengeService: ERROR getting daily challenges: $e");
      return [];
    }
  }

  Future<List<ChallengeModel>> getWeeklyChallenges() async {
    final userId = _authService.currentUserId;
    if (userId == null) return [];
    
    try {
      final response = await _supabase
          .from('challenges')
          .select()
          .eq('user_id', userId)
          .eq('type', 'weekly');
      
      final List<dynamic> data = response as List<dynamic>;

      if (data.isEmpty) {
         await _generateWeeklyChallenges(userId);
         final newResponse = await _supabase
            .from('challenges')
            .select()
            .eq('user_id', userId)
            .eq('type', 'weekly');
         return (newResponse as List).map((m) => ChallengeModel.fromMap(m)).toList();
      }
      return data.map((m) => ChallengeModel.fromMap(m)).toList();
    } catch (e) {
      print("Error getting weekly challenges: $e");
      return [];
    }
  }

  Future<void> _generateDailyChallenges(String userId) async {
    final now = DateTime.now().toIso8601String();
    
    final challenges = [
      ChallengeModel(
        title: "Daily Drill: Passing",
        description: "Complete 1 Passing Tutorial",
        rewardPoints: 50,
        type: 'daily',
        category: 'Passing',
        createdAt: now,
      ),
      ChallengeModel(
        title: "AR Quick Session",
        description: "Practice in AR for 3 minutes",
        rewardPoints: 30,
        type: 'daily',
        timeLimit: 180,
        category: 'AR',
        createdAt: now,
      ),
      ChallengeModel(
        title: "Learn Something New",
        description: "Watch a training video you haven't seen",
        rewardPoints: 20,
        type: 'daily',
        createdAt: now,
      ),
    ];

    final List<Map<String, dynamic>> toInsert = challenges.map((c) {
       return {
         'user_id': userId,
         'title': c.title,
         'description': c.description,
         'reward_points': c.rewardPoints,
         'type': c.type,
         'category': c.category,
         'time_limit': c.timeLimit,
         'created_at': c.createdAt,
         'is_completed': false,
       };
    }).toList();

    await _supabase.from('challenges').insert(toInsert);
  }

  Future<void> _generateWeeklyChallenges(String userId) async {
    final now = DateTime.now().toIso8601String();
    
    final challenges = [
        ChallengeModel(
          title: 'Weekly Dribbling Master',
          description: 'Complete 3 dribbling tutorials this week',
          rewardPoints: 200,
          type: 'weekly',
          category: 'Dribbling',
          createdAt: now,
        ),
        ChallengeModel(
          title: 'Consistency King',
          description: 'Maintain a 5-day streak',
          rewardPoints: 500,
          type: 'weekly',
          createdAt: now,
        ),
        ChallengeModel(
          title: 'AR Sharpshooter',
          description: 'Score 70%+ in AR drills',
          rewardPoints: 300,
          type: 'weekly',
          category: 'AR',
          targetScore: 70,
          createdAt: now,
        ),
    ];
    
    final List<Map<String, dynamic>> toInsert = challenges.map((c) {
       return {
         'user_id': userId,
         'title': c.title,
         'description': c.description,
         'reward_points': c.rewardPoints,
         'type': c.type,
         'category': c.category,
         'target_score': c.targetScore,
         'created_at': c.createdAt,
         'is_completed': false,
       };
    }).toList();

    await _supabase.from('challenges').insert(toInsert);
  }

  Future<void> markCompleted(int challengeId) async {
    // Note: Supabase likely uses a BigInt ID. We receive int here.
    // Ensure ID exists.
    
    try {
      await _supabase.from('challenges').update({
        'is_completed': true
      }).eq('id', challengeId);
    } catch (e) {
      print("Error marking challenge complete: $e");
    }
  }
}
