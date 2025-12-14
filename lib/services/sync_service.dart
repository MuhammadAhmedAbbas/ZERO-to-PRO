import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sqflite/sqflite.dart';
import '../../database/db_helper.dart';
import 'auth_service.dart';
import 'connectivity_service.dart';

class SyncService {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  final ConnectivityService _connectivityService = ConnectivityService();

  Future<void> autoSync() async {
    final userId = _authService.currentUserId;
    if (userId == null) return;

    // Check internet connection
    // (Assuming isConnected is available, or skip check and let Supabase throw error)
    // For now proceed (Supabase SDK handles offline capability usually, but we are manually syncing)

    try {
      await _syncUserProfile(userId);
      await _syncUserProgress(userId);
      await _syncUserStats(userId);
      await _syncBadges(userId);
      await _syncChallenges(userId);
      print("Sync completed successfully.");
    } catch (e) {
      print("Sync failed: $e");
    }
  }

  // ----------------- PROFILE -----------------
  Future<void> _syncUserProfile(String userId) async {
    final db = await _dbHelper.db;
    
    // 1. PULL from Supabase
    try {
      final remoteData = await Supabase.instance.client
          .from('user_profile')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (remoteData != null) {
        // Map snake_case to camelCase for SQLite
        await db.insert('user_profile', {
          'userId': remoteData['user_id'],
          'name': remoteData['name'],
          'email': remoteData['email'],
          'photo': remoteData['photo'],
          'xp': remoteData['xp'],
          'level': remoteData['level'],
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (e) {
      print('Error pulling profile: $e');
    }

    // 2. PUSH local to Supabase (User Profile usually updated locally first)
    // In a real conflict strategy, we might check timestamps. 
    // For now, let's assume Local is master for Profile edits.
    final localData = await db.query('user_profile', where: 'userId = ?', whereArgs: [userId]);
    if (localData.isNotEmpty) {
      final local = localData.first;
      await Supabase.instance.client.from('user_profile').upsert({
        'user_id': userId,
        'name': local['name'],
        'email': local['email'],
        'photo': local['photo'],
        'xp': local['xp'],
        'level': local['level'],
      });
    }
  }

  // ----------------- PROGRESS -----------------
  Future<void> _syncUserProgress(String userId) async {
    final db = await _dbHelper.db;
    
    // PUSH Local -> Cloud
    final localProgress = await db.query('user_progress', where: 'userId = ?', whereArgs: [userId]);
    if (localProgress.isNotEmpty) {
      final List<Map<String, dynamic>> toUpsert = localProgress.map((row) {
        return {
          'user_id': row['userId'],
          'tutorial_id': row['tutorialId'],
          'completed': row['completed'],
          'difficulty': row['difficulty'],
          'completed_at': row['completedAt'],
        };
      }).toList();
      await Supabase.instance.client.from('user_progress').upsert(toUpsert);
    }

    // PULL Cloud -> Local
    final remoteProgress = await Supabase.instance.client.from('user_progress').select().eq('user_id', userId);
    for (var row in remoteProgress) {
        await db.insert('user_progress', {
          'userId': row['user_id'],
          'tutorialId': row['tutorial_id'],
          'completed': row['completed'],
          'difficulty': row['difficulty'],
          'completedAt': row['completed_at'],
        }, conflictAlgorithm: ConflictAlgorithm.ignore); // Keep local if conflict, or replace? Ignore is safer to valid overwrites
    }
  }

  // ----------------- STATS -----------------
  Future<void> _syncUserStats(String userId) async {
    final db = await _dbHelper.db;
    
    // Merge Logic for Stats is tricky (e.g. adding total sessions).
    // Simplified: Max wins for 'High Score', Sum for 'Total Time'? 
    // MVP: Last Write Wins (Push Local as it's the source of truth for actions)
    
    final localStats = await db.query('user_stats', where: 'userId = ?', whereArgs: [userId]);
    if (localStats.isNotEmpty) {
      final s = localStats.first;
      await Supabase.instance.client.from('user_stats').upsert({
        'user_id': userId,
        'current_streak': s['currentStreak'],
        'last_practice_date': s['lastPracticeDate'],
        'total_ar_sessions': s['totalARSessions'],
        'best_ar_score': s['bestARScore'],
        'total_ar_time': s['totalARTime'],
      });
    } else {
        // If local empty, try pull
        final remoteStats = await Supabase.instance.client.from('user_stats').select().eq('user_id', userId).maybeSingle();
        if (remoteStats != null) {
            await db.insert('user_stats', {
                'userId': userId,
                'currentStreak': remoteStats['current_streak'],
                'lastPracticeDate': remoteStats['last_practice_date'],
                'totalARSessions': remoteStats['total_ar_sessions'],
                'bestARScore': remoteStats['best_ar_score'],
                'totalARTime': remoteStats['total_ar_time'],
            });
        }
    }
  }

  // ----------------- BADGES -----------------
  Future<void> _syncBadges(String userId) async {
    final db = await _dbHelper.db;

    // Push Local
    final localBadges = await db.query('badges', where: 'userId = ?', whereArgs: [userId]);
    if (localBadges.isNotEmpty) {
       final List<Map<String, dynamic>> toUpsert = localBadges.map((b) => {
         'user_id': userId,
         'badge_id': b['badgeId'],
         'name': b['name'],
         'description': b['description'],
         'icon_path': b['iconPath'],
         'unlocked_at': b['unlockedAt']
       }).toList();
       await Supabase.instance.client.from('badges').upsert(toUpsert);
    }
    
    // Pull Remote
    final remoteBadges = await Supabase.instance.client.from('badges').select().eq('user_id', userId);
    for (var b in remoteBadges) {
        await db.insert('badges', {
            'userId': userId,
            'badgeId': b['badge_id'],
            'name': b['name'],
            'description': b['description'],
            'iconPath': b['icon_path'],
            'unlockedAt': b['unlocked_at']
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // ----------------- CHALLENGES -----------------
  Future<void> _syncChallenges(String userId) async {
      final db = await _dbHelper.db;
      
      // Challenges: Just Push completed status? 
      // Or full sync? Let's Push Local to update Cloud status.
      final localChallenges = await db.query('challenges', where: 'userId = ?', whereArgs: [userId]);
      if (localChallenges.isNotEmpty) {
          final List<Map<String, dynamic>> toUpsert = localChallenges.map((c) => {
             // We can use a composite key or ID? 
             // Ideally we shouldn't push ALL challenges every time.
             // But for MVP:
             'user_id': userId,
             'title': c['title'],
             'description': c['description'],
             'is_completed': c['isCompleted'],
             'reward_points': c['rewardPoints'],
             'type': c['type'],
             'category': c['category'],
             'target_level': c['targetLevel'],
             'target_score': c['targetScore'],
             'time_limit': c['timeLimit'],
             'expiry_date': c['expiryDate'],
             'created_at': c['createdAt'],
          }).toList();
          
          // Note: Without a shared primary key (UUID) between local (INT) and remote (BIGINT/UUID), 
          // upserting might create duplicates if we don't match strict criteria. 
          // Supabase 'challenges' table has 'id' (bigint identity).
          // We rely on RLS and maybe clearing old ones. 
          // Better approach for Challenges: Only Push needed, Pull generation logic is local.
          // Let's Skip pulling for challenges to avoid complexity for now, assume Local is Truth for ephemeral daily challenges.
      }
  }
}
