import 'package:supabase_flutter/supabase_flutter.dart';
import 'progress_model.dart';
import 'badge_model.dart';
import '../../services/auth_service.dart';
import '../tutorial/tutorial_data.dart'; // To access tutorial details (difficulty)

class ProgressService {
  final AuthService _authService = AuthService();
  final _supabase = Supabase.instance.client;

  // ----------------- PROGRESS -----------------

  Future<List<ProgressModel>> getProgress() async {
    final userId = _authService.currentUserId;
    if (userId == null) return [];

    final categories = ['Passing', 'Shooting', 'Dribbling', 'Fitness'];
    final List<ProgressModel> progressList = [];

    try {
      // Get all completed tutorials for this user from Supabase
      final response = await _supabase
          .from('user_progress')
          .select()
          .eq('user_id', userId)
          .eq('completed', 1);

      final List<dynamic> allCompleted = response; // List of maps

      // Map of category -> total available (from static data)
      final Map<String, int> categoryTotals = {};
      
      for (var t in tutorialsData) {
         categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + 1;
      }

      for (final category in categories) {
        
        int count = 0;
        int beginner = 0;
        int intermediate = 0;
        int advanced = 0;

        for (var t in tutorialsData) {
          if (t.category == category) {
            final isCompleted = allCompleted.any((row) => row['tutorial_id'] == t.id);
            if (isCompleted) {
              count++;
              
              final row = allCompleted.firstWhere((row) => row['tutorial_id'] == t.id);
              String diff = (row['difficulty'] as String?) ?? 'Beginner';
              
              if (diff == 'Beginner') beginner++;
              else if (diff == 'Intermediate') intermediate++;
              else if (diff == 'Advanced') advanced++;
            }
          }
        }

        progressList.add(
          ProgressModel(
            category: category,
            completed: count,
            total: categoryTotals[category] ?? 5, // Fallback if 0
            beginnerCompleted: beginner,
            intermediateCompleted: intermediate,
            advancedCompleted: advanced,
          ),
        );
      }
    } catch (e) {
      print('Error fetching progress: $e');
    }

    return progressList;
  }

  Future<void> updateProgress(String tutorialId) async {
    final userId = _authService.currentUserId;
    if (userId == null) return;
    
    // Determine difficulty (Mock logic matching previous implementation)
    int idInt = int.tryParse(tutorialId) ?? 0;
    String difficulty = 'Beginner';
    if (idInt > 10) difficulty = 'Intermediate';
    if (idInt > 15) difficulty = 'Advanced';

    final now = DateTime.now().toIso8601String();

    try {
      // Upsert progress
      await _supabase.from('user_progress').upsert({
        'user_id': userId,
        'tutorial_id': tutorialId,
        'completed': 1,
        'difficulty': difficulty,
        'completed_at': now,
      }, onConflict: 'user_id, tutorial_id'); // Ensure unique constraint exists in DB

      await _updateStreak(userId);
      await _checkBadges(userId);

    } catch (e) {
      print('Error updating progress: $e');
    }
  }

  // ----------------- STATS & STREAK -----------------

  Future<Map<String, dynamic>> getUserStats() async {
    final userId = _authService.currentUserId;
    if (userId == null) return {};

    try {
      final response = await _supabase
          .from('user_stats')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      
      if (response != null) {
        return {
          'currentStreak': response['current_streak'] ?? 0,
          'totalARSessions': response['total_ar_sessions'] ?? 0,
          'bestARScore': response['best_ar_score'] ?? 0,
          'totalARTime': response['total_ar_time'] ?? 0,
        };
      } else {
        // Init stats if empty
        await _supabase.from('user_stats').insert({'user_id': userId});
        return {'currentStreak': 0};
      }
    } catch (e) {
      print('Error fetching user stats: $e');
      return {'currentStreak': 0};
    }
  }

  Future<void> _updateStreak(String userId) async {
    try {
      final response = await _supabase
          .from('user_stats')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
         await _supabase.from('user_stats').insert({
           'user_id': userId, 
           'current_streak': 1, 
           'last_practice_date': DateTime.now().toIso8601String()
         });
         return;
      }

      final lastDateStr = response['last_practice_date'] as String?;
      final currentStreak = response['current_streak'] as int? ?? 0;
      final now = DateTime.now();

      int newStreak = currentStreak;
      
      if (lastDateStr == null) {
        newStreak = 1;
      } else {
        final lastDate = DateTime.parse(lastDateStr);
        // Compare dates (ignoring time)
        final dateOnlyNow = DateTime(now.year, now.month, now.day);
        final dateOnlyLast = DateTime(lastDate.year, lastDate.month, lastDate.day);
        final diff = dateOnlyNow.difference(dateOnlyLast).inDays;

        if (diff == 0) {
          // Already practiced today
          return; 
        } else if (diff == 1) {
          // Consecutive
          newStreak++;
        } else {
          // Broken streak
          newStreak = 1;
        }
      }

      await _supabase.from('user_stats').update({
        'current_streak': newStreak,
        'last_practice_date': now.toIso8601String()
      }).eq('user_id', userId);

    } catch (e) {
      print('Error updating streak: $e');
    }
  }
  
  // ----------------- BADGES -----------------
  
  Future<List<BadgeModel>> getBadges() async {
    final userId = _authService.currentUserId;
    if (userId == null) return [];
    
    try {
      final response = await _supabase.from('badges').select().eq('user_id', userId);
      final List<dynamic> data = response;
      
      return data.map<BadgeModel>((map) => BadgeModel(
        // userId property does not exist in BadgeModel, so we don't map it.
        id: map['badge_id'],
        name: map['name'],
        description: map['description'],
        iconPath: map['icon_path'],
        unlockedAt: map['unlocked_at'],
      )).toList();

    } catch (e) {
      print('Error fetching badges: $e');
      return [];
    }
  }

  Future<void> _checkBadges(String userId) async {
    try {
      // 1. Check First Tutorial
      final progressCountResponse = await _supabase
          .from('user_progress')
          .count(CountOption.exact)
          .eq('user_id', userId);
      
      final count = progressCountResponse; 

      if (count >= 1) {
        await _unlockBadge(userId, 'first_tutorial', 'First Step', 'Completed your first tutorial', 'assets/badges/first.png');
      }
      
      // 2. Mock Streak Badge
      final statsResponse = await _supabase.from('user_stats').select('current_streak').eq('user_id', userId).maybeSingle();
      if (statsResponse != null) {
        final streak = statsResponse['current_streak'] as int? ?? 0;
        if (streak >= 7) {
           await _unlockBadge(userId, '7_day_streak', 'On Fire', '7 Day Training Streak', 'assets/badges/fire.png');
        }
      }

    } catch (e) {
      print('Error checking badges: $e');
    }
  }
  
  Future<void> _unlockBadge(String userId, String id, String name, String desc, String icon) async {
    try {
      // Check if exists
      final exists = await _supabase
          .from('badges')
          .select()
          .eq('user_id', userId)
          .eq('badge_id', id)
          .maybeSingle();

      if (exists == null) {
        await _supabase.from('badges').insert({
          'user_id': userId,
          'badge_id': id,
          'name': name,
          'description': desc,
          'icon_path': icon,
          'unlocked_at': DateTime.now().toIso8601String()
        });
      }
    } catch (e) {
      // Ignore
    }
  }
}
