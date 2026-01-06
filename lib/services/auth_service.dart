import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // Auth state stream (emits user ID or null)
  Stream<String?> get authStateChanges {
    return Supabase.instance.client.auth.onAuthStateChange.map((data) {
      final Session? session = data.session;
      return session?.user.id;
    });
  }

  // Get current user ID
  String? get currentUserId => Supabase.instance.client.auth.currentUser?.id;

  // Get current user email
  String? get currentUserEmail => Supabase.instance.client.auth.currentUser?.email;

  // Sign up
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: name != null ? {'name': name} : null,
      );
      if (response.user == null) {
        throw Exception('Sign up failed: No user returned');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Sign in
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw Exception('Sign in failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  // Password Reset
  Future<void> resetPassword(String email) async {
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
    } catch (e) {
      // Re-throw to handle in UI
      throw Exception('Failed to send password reset email: $e');
    }
  }

  bool get isLoggedIn => Supabase.instance.client.auth.currentUser != null;
}


