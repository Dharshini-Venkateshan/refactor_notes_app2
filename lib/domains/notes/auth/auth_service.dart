import 'package:supabase_flutter/supabase_flutter.dart';

/// A service for handling authentication via Supabase.
class AuthService {
  /// Creates an [AuthService] with the given Supabase [client].
  AuthService(this.client);

  /// Supabase client instance used for authentication.
  final SupabaseClient client;

  /// Returns the currently signed-in user, or `null` if none.
  User? get currentUser => client.auth.currentUser;

  /// Stream of authentication state changes.
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Signs in a user with [email] and [password].
  ///
  /// Throws an [Exception] if sign-in fails.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) {
      throw Exception('Sign in failed');
    }
  }

  /// Signs up a user with [email] and [password].
  ///
  /// Throws an [Exception] if sign-up fails.
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
    );
    if (response.user == null) {
      throw Exception('Sign up failed');
    }
  }

  /// Signs out the currently authenticated user.
  Future<void> signOut() async {
    await client.auth.signOut();
  }
}
