

import 'package:flutter_notes_app_week7/domains/notes/auth/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


/// Provides a singleton instance of [AuthService].
///
/// Wraps Supabase authentication APIs and exposes
/// auth-related functionality to the app.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(Supabase.instance.client);
});

/// Emits authentication state changes from Supabase.
///
/// This provider updates whenever the user's authentication
/// status changes (sign in, sign out, token refresh).
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});
/// Provides the currently authenticated [User], if any.
///
/// Returns `null` when no user is signed in.
final currentUserProvider = Provider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.currentUser;
});
