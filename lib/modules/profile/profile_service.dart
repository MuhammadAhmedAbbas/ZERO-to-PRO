import '../../database/db_helper.dart';
import 'profile_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/connectivity_service.dart';

class ProfileService {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final ConnectivityService _connectivityService = ConnectivityService();

  Future<ProfileModel?> getUser() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return null;

    // Try to get from local database first
    final db = await _dbHelper.db;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_profile',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    if (maps.isNotEmpty) {
      return ProfileModel.fromMap(maps.first);
    }

    // If not in local, try Firebase (if online)
    if (await _connectivityService.isConnected()) {
      try {
        final profile = await _firestoreService.getUserProfile(userId);
        if (profile != null) {
          // Save to local for offline access
          await _saveToLocal(userId, profile);
          return profile;
        }
      } catch (e) {
        print('Error fetching profile from Firebase: $e');
      }
    }

    return null;
  }

  Future<void> updateUser(ProfileModel user) async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    // Always save to local first (for offline support)
    await _saveToLocal(userId, user);

    // If online, also save to Firebase
    if (await _connectivityService.isConnected()) {
      try {
        await _firestoreService.saveUserProfile(userId, user);
      } catch (e) {
        print('Error saving profile to Firebase: $e');
        // Continue even if Firebase save fails (data is in local DB)
      }
    }
  }

  Future<void> _saveToLocal(String userId, ProfileModel user) async {
    final db = await _dbHelper.db;
    final profileMap = user.toMap();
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

  Future<void> addXP(int amount) async {
    final user = await getUser();
    if (user != null) {
      final newXP = user.xp + amount;
      final newLevel = (newXP / 1000).floor() + 1;

      final updatedUser = user.copyWith(xp: newXP, level: newLevel);

      await updateUser(updatedUser);
    }
  }

  Future<int> getCompletedTutorialsCount() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return 0;

    final db = await _dbHelper.db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM user_progress WHERE userId = ? AND completed = 1',
      [userId],
    );
    return result.first['count'] as int? ?? 0;
  }
}


