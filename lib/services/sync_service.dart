import '../database/db_helper.dart';
import '../modules/profile/profile_model.dart';
import '../modules/challenges/challenge_model.dart';
import 'firestore_service.dart';
import 'connectivity_service.dart';
import 'auth_service.dart';

class SyncService {
  final DBHelper _dbHelper = DBHelper();
  final FirestoreService _firestoreService = FirestoreService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final AuthService _authService = AuthService();

  // Sync all data from Firebase to SQLite
  Future<void> syncFromFirebase() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    try {
      // Sync profile
      final profile = await _firestoreService.getUserProfile(userId);
      if (profile != null) {
        await _saveProfileToLocal(userId, profile);
      }

      // Sync progress
      final progressList = await _firestoreService.getUserProgress(userId);
      await _saveProgressToLocal(userId, progressList);

      // Sync challenges
      final rawChallenges = await _firestoreService.getUserChallengesRaw(userId);
      await _saveChallengesToLocalFromFirestore(userId, rawChallenges);
    } catch (e) {
      print('Error syncing from Firebase: $e');
      rethrow;
    }
  }

  // Sync all data from SQLite to Firebase
  Future<void> syncToFirebase() async {
    if (!await _connectivityService.isConnected()) {
      return; // Skip if offline
    }

    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    try {
      // Get profile from local
      final profile = await _getProfileFromLocal(userId);
      
      // Get progress from local
      final progressList = await _getProgressFromLocal(userId);
      
      // Get challenges from local
      final challenges = await _getChallengesFromLocal(userId);

      // Sync to Firebase
      if (profile != null || progressList.isNotEmpty || challenges.isNotEmpty) {
        await _firestoreService.syncAllUserData(
          userId,
          profile: profile,
          progress: progressList,
          challenges: challenges,
        );
      }
    } catch (e) {
      print('Error syncing to Firebase: $e');
      rethrow;
    }
  }

  // Auto-sync: Sync both ways intelligently
  Future<void> autoSync() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    final isConnected = await _connectivityService.isConnected();
    
    if (isConnected) {
      // When online, sync both ways
      try {
        // First, push local changes to Firebase
        await syncToFirebase();
        
        // Then, pull latest from Firebase
        await syncFromFirebase();
      } catch (e) {
        print('Error during auto-sync: $e');
      }
    }
  }

  // Local database helpers
  Future<void> _saveProfileToLocal(String userId, ProfileModel profile) async {
    final db = await _dbHelper.db;
    final profileMap = profile.toMap();
    profileMap['userId'] = userId;

    final existing = await db.query(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    if (existing.isEmpty) {
      await db.insert('user_profile', profileMap);
    } else {
      await db.update(
        'user_profile',
        profileMap,
        where: 'userId = ?',
        whereArgs: [userId],
      );
    }
  }

  Future<ProfileModel?> _getProfileFromLocal(String userId) async {
    final db = await _dbHelper.db;
    final result = await db.query(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      return ProfileModel.fromMap(result.first);
    }
    return null;
  }

  Future<void> _saveProgressToLocal(
      String userId, List<Map<String, dynamic>> progressList) async {
    final db = await _dbHelper.db;

    for (final progress in progressList) {
      final progressData = {
        'userId': userId,
        'tutorialId': progress['tutorialId'],
        'completed': progress['completed'] == true ? 1 : 0,
      };

      final existing = await db.query(
        'user_progress',
        where: 'userId = ? AND tutorialId = ?',
        whereArgs: [userId, progress['tutorialId']],
      );

      if (existing.isEmpty) {
        await db.insert('user_progress', progressData);
      } else {
        await db.update(
          'user_progress',
          progressData,
          where: 'userId = ? AND tutorialId = ?',
          whereArgs: [userId, progress['tutorialId']],
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> _getProgressFromLocal(
      String userId) async {
    final db = await _dbHelper.db;
    return await db.query(
      'user_progress',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<void> _saveChallengesToLocalFromFirestore(
      String userId, List<Map<String, dynamic>> challengesData) async {
    final db = await _dbHelper.db;

    for (final challengeData in challengesData) {
      final firestoreId = challengeData['firestoreId'] as String?;
      final challengeMap = Map<String, dynamic>.from(challengeData);
      challengeMap.remove('firestoreId'); // Remove before creating model
      challengeMap['userId'] = userId;
      
      final challenge = ChallengeModel.fromMap(challengeMap);
      final challengeMapForDb = challenge.toMap();
      challengeMapForDb['userId'] = userId;
      challengeMapForDb['firestoreId'] = firestoreId;
      
      // Check existing challenges by firestoreId or title+type
      List<Map<String, dynamic>> existing;
      if (firestoreId != null) {
        existing = await db.query(
          'challenges',
          where: 'userId = ? AND firestoreId = ?',
          whereArgs: [userId, firestoreId],
        );
      } else {
        existing = await db.query(
          'challenges',
          where: 'userId = ? AND title = ? AND type = ?',
          whereArgs: [userId, challenge.title, challenge.type],
        );
      }

      if (existing.isEmpty) {
        // Insert new challenge
        challengeMapForDb.remove('id'); // Remove id for insert
        await db.insert('challenges', challengeMapForDb);
      } else {
        // Update existing challenge, preserve local ID
        final localId = existing.first['id'];
        challengeMapForDb['id'] = localId;
        await db.update(
          'challenges',
          challengeMapForDb,
          where: 'id = ? AND userId = ?',
          whereArgs: [localId, userId],
        );
      }
    }
  }

  Future<List<ChallengeModel>> _getChallengesFromLocal(
      String userId) async {
    final db = await _dbHelper.db;
    final result = await db.query(
      'challenges',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return result.map((map) => ChallengeModel.fromMap(map)).toList();
  }
}

