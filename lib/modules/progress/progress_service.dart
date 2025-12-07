import '../../database/db_helper.dart';
import 'progress_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/connectivity_service.dart';

class ProgressService {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final ConnectivityService _connectivityService = ConnectivityService();

  Future<List<ProgressModel>> getProgress() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return [];

    final db = await _dbHelper.db;
    
    final categories = ['Passing', 'Shooting', 'Dribbling', 'Fitness'];
    final List<ProgressModel> progressList = [];

    for (final category in categories) {
      // Count completed tutorials for this category
      final categoryLower = category.toLowerCase();
      final List<Map<String, dynamic>> results = await db.query(
        'user_progress',
        where: 'userId = ? AND tutorialId LIKE ? AND completed = ?',
        whereArgs: [userId, '${categoryLower}_%', 1],
      );
      
      progressList.add(ProgressModel(
        category: category,
        completed: results.length,
        total: 5, // Assuming 5 tutorials per category
      ));
    }

    return progressList;
  }

  Future<void> updateProgress(String tutorialId) async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;

    // Always save to local first (for offline support)
    await _saveToLocal(userId, tutorialId);

    // If online, also save to Firebase
    if (await _connectivityService.isConnected()) {
      try {
        await _firestoreService.saveProgress(userId, tutorialId);
      } catch (e) {
        print('Error saving progress to Firebase: $e');
        // Continue even if Firebase save fails (data is in local DB)
      }
    }
  }

  Future<void> _saveToLocal(String userId, String tutorialId) async {
    final db = await _dbHelper.db;
    
    // Check if progress already exists
    final existing = await db.query(
      'user_progress',
      where: 'userId = ? AND tutorialId = ?',
      whereArgs: [userId, tutorialId],
    );

    if (existing.isEmpty) {
      // Insert new progress
      await db.insert('user_progress', {
        'userId': userId,
        'tutorialId': tutorialId,
        'completed': 1,
      });
    } else {
      // Update existing progress
      await db.update(
        'user_progress',
        {'completed': 1},
        where: 'userId = ? AND tutorialId = ?',
        whereArgs: [userId, tutorialId],
      );
    }
  }
}

