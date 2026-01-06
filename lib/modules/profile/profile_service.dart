import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive/hive.dart';
import 'profile_model.dart';
import '../../services/auth_service.dart';

class ProfileService {
  final AuthService _authService = AuthService();
  final _supabase = Supabase.instance.client;
  final Box<ProfileModel> _profileBox = Hive.box<ProfileModel>('user_profile_box');

  Future<ProfileModel?> getUser() async {
    final userId = _authService.currentUserId;
    if (userId == null) return null;

    try {
      print("ProfileService: Fetching user $userId from Supabase...");
      final data = await _supabase
          .from('user_profile')
          .select()
          .eq('user_id', userId) // Changed to user_id to match Supabase schema
          .maybeSingle();

      if (data != null) {
        print("ProfileService: User found.");
        // Map back from snake_case if needed (though model expects simple keys, let's check)
        // ProfileModel expects 'photo', 'name', etc.
        // If Supabase returns 'user_id', we might need to map it if ProfileModel uses it? 
        // ProfileModel uses 'id' (int) and doesn't store 'userId' (String UUID) explicitly in fields?
        // Wait, ProfileModel has 'id' (int) which is likely the SQLite ID.
        // ProfileModel uses 'id' (int) and doesn't store 'userId' (String UUID) explicitly in fields?
        // Wait, ProfileModel has 'id' (int) which is likely the SQLite ID.
        // We should ignore the ID for now or map user_id if needed.
        final profile = ProfileModel.fromMap(data);
        
        // Cache profile
        await _profileBox.put('current_user', profile);
        return profile;
      } else {
        print("ProfileService: User not found in Supabase.");
      }
    } catch (e) {
      print("ProfileService: Error fetching user: $e");
      // Fallback to cache
      if (_profileBox.containsKey('current_user')) {
          print("ProfileService: Returning cached profile.");
          return _profileBox.get('current_user');
      }
    }
    
    // Fallback to cache if null
     if (_profileBox.containsKey('current_user')) {
          print("ProfileService: Returning cached profile (fallback).");
          return _profileBox.get('current_user');
      }

    return null;
  }

  Future<void> updateUser(ProfileModel user) async {
    final userId = _authService.currentUserId;
    if (userId == null) {
      print("ProfileService: Cannot update user, userId is null");
      return;
    }

    print("ProfileService: Updating user $userId in Supabase");
    
    // Create map with snake_case keys for Supabase
    final profileMap = {
      'user_id': userId,
      'name': user.name,
      'email': user.email,
      'photo': user.photo,
      'country': user.country,
      'phone_number': user.phoneNumber,
      'xp': user.xp,
      'level': user.level,
      // 'id': user.id // Don't send local ID to Supabase unless it's the primary key there (usually BigInt identity)
    };
    
    try {
      await _supabase.from('user_profile').upsert(profileMap);
      // Cache update
      await _profileBox.put('current_user', user);
      print("ProfileService: Update successful.");
    } catch (e) {
      print("ProfileService: Error updating user: $e");
    }
  }

  Future<void> changePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      print("ProfileService: Password updated successfully.");
    } catch (e) {
      print("ProfileService: Error updating password: $e");
      throw Exception('Failed to update password: $e');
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
    final userId = _authService.currentUserId;
    if (userId == null) return 0;

    try {
      // Assuming 'user_progress' is also on Supabase now
      // Assuming 'user_progress' is also on Supabase now
      final response = await _supabase
          .from('user_progress')
          .count(CountOption.exact)
          .eq('user_id', userId)
          .eq('completed', 1);
      
      return response;
    } catch (e) {
      print("Error getting completed tutorials count: $e");
      return 0;
    }
  }
}
