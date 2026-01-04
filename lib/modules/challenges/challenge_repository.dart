import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'challenge_model.dart';
import 'challenge_service.dart';

class ChallengeRepository {
  final ChallengeService _challengeService = ChallengeService();
  final Box<ChallengeModel> _dailyBox = Hive.box<ChallengeModel>('daily_challenges');
  final Box<ChallengeModel> _weeklyBox = Hive.box<ChallengeModel>('weekly_challenges');
  final Box _activeBox = Hive.box('active_challenges');

  Future<bool> _isOnline() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return !connectivityResult.contains(ConnectivityResult.none);
  }

  Future<List<ChallengeModel>> getDailyChallenges() async {
    if (await _isOnline()) {
      try {
        final challenges = await _challengeService.getDailyChallenges();
        await _dailyBox.clear();
        await _dailyBox.addAll(challenges);
        return challenges;
      } catch (e) {
        print("Error fetching daily challenges online: $e");
        return _dailyBox.values.toList();
      }
    } else {
      return _dailyBox.values.toList();
    }
  }

  Future<List<ChallengeModel>> getWeeklyChallenges() async {
    if (await _isOnline()) {
      try {
        final challenges = await _challengeService.getWeeklyChallenges();
        await _weeklyBox.clear();
        await _weeklyBox.addAll(challenges);
        return challenges;
      } catch (e) {
        print("Error fetching weekly challenges online: $e");
        return _weeklyBox.values.toList();
      }
    } else {
      return _weeklyBox.values.toList();
    }
  }
  
  Future<void> _generateWeeklyChallenges(String userId) async {
    // ... logic is in service, repo just delegates ...
  }
  
  // State Persistence for "In Progress"
  void setChallengeInProgress(String challengeTitle) {
      _activeBox.put(challengeTitle, true);
  }

  bool isChallengeInProgress(String challengeTitle) {
      return _activeBox.get(challengeTitle, defaultValue: false);
  }

  Future<void> markCompleted(int challengeId) async {
      await _challengeService.markCompleted(challengeId);
  }
}

