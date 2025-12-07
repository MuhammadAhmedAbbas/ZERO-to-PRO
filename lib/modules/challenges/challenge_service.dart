import '../../database/db_helper.dart';
import 'challenge_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/connectivity_service.dart';

class ChallengeService {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final ConnectivityService _connectivityService = ConnectivityService();

  Future<List<ChallengeModel>> fetchChallenges() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return [];

    try {
      final db = await _dbHelper.db;

      // Check if challenges exist in local database
      final existing = await db.query(
        'challenges',
        where: 'userId = ?',
        whereArgs: [userId],
      );

      // Auto-generate if empty
      if (existing.isEmpty) {
        await _generateDefaultChallenges(userId);
        // Query again after generation
        final List<Map<String, dynamic>> maps = await db.query(
          'challenges',
          where: 'userId = ?',
          whereArgs: [userId],
        );
        return List<ChallengeModel>.from(
          maps.map((map) => ChallengeModel.fromMap(map)),
        );
      }

      return List<ChallengeModel>.from(
        existing.map((map) => ChallengeModel.fromMap(map)),
      );
    } catch (e) {
      print('Error fetching challenges: $e');
      return [];
    }
  }

  Future<void> _generateDefaultChallenges(String userId) async {
    try {
      final db = await _dbHelper.db;
      final now = DateTime.now().toIso8601String();

      final defaultChallenges = [
        ChallengeModel(
          title: 'Complete 3 Passing Drills',
          description:
              'Practice your passing skills by completing 3 passing tutorials',
          rewardPoints: 50,
          type: 'daily',
          createdAt: now,
        ),
        ChallengeModel(
          title: '10 Finesse Shots',
          description:
              'Master the art of finesse shooting with 10 practice shots',
          rewardPoints: 75,
          type: 'daily',
          createdAt: now,
        ),
        ChallengeModel(
          title: '20 Minutes Fitness',
          description: 'Complete fitness training for at least 20 minutes',
          rewardPoints: 100,
          type: 'daily',
          createdAt: now,
        ),
        ChallengeModel(
          title: 'Weekly Dribbling Master',
          description: 'Complete all dribbling tutorials this week',
          rewardPoints: 200,
          type: 'weekly',
          createdAt: now,
        ),
        ChallengeModel(
          title: 'Perfect Week',
          description: 'Complete all daily challenges for 7 days',
          rewardPoints: 500,
          type: 'weekly',
          createdAt: now,
        ),
      ];

      for (final challenge in defaultChallenges) {
        final challengeMap = challenge.toMap();
        challengeMap['userId'] = userId;
        await db.insert('challenges', challengeMap);
      }

      // If online, also save to Firebase
      if (await _connectivityService.isConnected()) {
        try {
          for (final challenge in defaultChallenges) {
            await _firestoreService.saveChallenge(userId, challenge, firestoreId: null);
          }
        } catch (e) {
          print('Error saving default challenges to Firebase: $e');
        }
      }
    } catch (e) {
      print('Error generating default challenges: $e');
    }
  }

  Future<void> markCompleted(int challengeId) async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    final db = await _dbHelper.db;
    
    // Update local database
    await db.update(
      'challenges',
      {'isCompleted': 1},
      where: 'id = ? AND userId = ?',
      whereArgs: [challengeId, userId],
    );

    // If online, also update Firebase
    if (await _connectivityService.isConnected()) {
      try {
        final challenges = await fetchChallenges();
        final challenge = challenges.firstWhere(
          (c) => c.id == challengeId,
        );
        // Get firestoreId from local database if available
        final db = await _dbHelper.db;
        final challengeData = await db.query(
          'challenges',
          where: 'id = ? AND userId = ?',
          whereArgs: [challengeId, userId],
        );
        final firestoreId = challengeData.isNotEmpty 
            ? challengeData.first['firestoreId'] as String?
            : null;
        
        await _firestoreService.saveChallenge(
          userId,
          challenge.copyWith(isCompleted: true),
          firestoreId: firestoreId,
        );
            } catch (e) {
        print('Error updating challenge in Firebase: $e');
      }
    }
  }

  Future<List<ChallengeModel>> getDailyChallenges() async {
    final all = await fetchChallenges();
    return all.where((c) => c.type == 'daily').toList();
  }

  Future<List<ChallengeModel>> getWeeklyChallenges() async {
    final all = await fetchChallenges();
    return all.where((c) => c.type == 'weekly').toList();
  }
}


