import 'package:cloud_firestore/cloud_firestore.dart';
import '../modules/profile/profile_model.dart';
import '../modules/challenges/challenge_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Profile operations
  Future<void> saveUserProfile(String userId, ProfileModel profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('profile')
          .doc('data')
          .set(profile.toMap());
    } catch (e) {
      throw Exception('Error saving profile to Firestore: $e');
    }
  }

  Future<ProfileModel?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('profile')
          .doc('data')
          .get();

      if (doc.exists && doc.data() != null) {
        return ProfileModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching profile from Firestore: $e');
    }
  }

  // Progress operations
  Future<void> saveProgress(String userId, String tutorialId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('progress')
          .doc(tutorialId)
          .set({
        'tutorialId': tutorialId,
        'completed': true,
        'completedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error saving progress to Firestore: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserProgress(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('progress')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('Error fetching progress from Firestore: $e');
    }
  }

  // Challenge operations
  Future<void> saveChallenge(String userId, ChallengeModel challenge, {String? firestoreId}) async {
    try {
      final challengeData = challenge.toMap();
      challengeData.remove('id'); // Remove local ID for Firestore
      challengeData.remove('firestoreId'); // Remove firestoreId from data

      if (firestoreId != null) {
        // Update existing challenge using firestoreId
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('challenges')
            .doc(firestoreId)
            .update(challengeData);
      } else {
        // Create new challenge
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('challenges')
            .add(challengeData);
      }
    } catch (e) {
      throw Exception('Error saving challenge to Firestore: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserChallengesRaw(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('challenges')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['firestoreId'] = doc.id; // Store Firestore document ID
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Error fetching challenges from Firestore: $e');
    }
  }

  Future<List<ChallengeModel>> getUserChallenges(String userId) async {
    try {
      final rawChallenges = await getUserChallengesRaw(userId);
      return rawChallenges.map((data) {
        // Remove firestoreId before creating model (it's not part of ChallengeModel)
        final firestoreId = data.remove('firestoreId');
        final challenge = ChallengeModel.fromMap(data);
        // Store firestoreId back for sync service to use
        data['firestoreId'] = firestoreId;
        return challenge;
      }).toList();
    } catch (e) {
      throw Exception('Error fetching challenges from Firestore: $e');
    }
  }

  // Batch operations for syncing
  Future<void> syncAllUserData(String userId, {
    ProfileModel? profile,
    List<Map<String, dynamic>>? progress,
    List<ChallengeModel>? challenges,
  }) async {
    try {
      final batch = _firestore.batch();

      // Sync profile
      if (profile != null) {
        final profileRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('profile')
            .doc('data');
        batch.set(profileRef, profile.toMap());
      }

      // Sync progress
      if (progress != null) {
        for (final prog in progress) {
          final progressRef = _firestore
              .collection('users')
              .doc(userId)
              .collection('progress')
              .doc(prog['tutorialId'] as String);
          batch.set(progressRef, {
            'tutorialId': prog['tutorialId'],
            'completed': prog['completed'],
            'syncedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      // Sync challenges
      if (challenges != null) {
        for (final challenge in challenges) {
          final challengeData = challenge.toMap();
          challengeData.remove('id');
          challengeData.remove('firestoreId');
          
          // Note: We'll create new documents here. The firestoreId will be 
          // updated in local DB when we sync back from Firestore
          final challengeRef = _firestore
              .collection('users')
              .doc(userId)
              .collection('challenges')
              .doc();
          batch.set(challengeRef, challengeData);
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Error syncing data to Firestore: $e');
    }
  }
}

