import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

final supabase = Supabase.instance.client;

/// Sign up a new user
Future<void> signUp(String email, String password) async {
  final response =await supabase.auth.signUp(
    email: email,
    password: password,
  );
  debugPrint('SignUp response: user=${response.user}, session=${response.session}');
  if (response.user == null || response.session == null) {
    throw Exception('Unknown signup error');
  }
}

/// Sign in an existing user
Future<void> signIn(String email, String password) async {
  final response = await supabase.auth.signInWithPassword(
    email: email,
    password: password,
  );
  

  if (response.user == null || response.session == null) {
    throw Exception( 'Unknown login error');
  }
}

/// Sign out the current user
Future<void> signOut() async {
  await supabase.auth.signOut();
}

/// Create a new note for the current user
Future<void> createNote(String title, String content) async {
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) {
    throw Exception('User not logged in');
    }

  await supabase.from('notes').insert({
    'title': title,
    'content': content,
    'user_id': userId,
  });
}

/// Fetch notes for the current user
Future<List<Map<String, dynamic>>> fetchNotes() async {
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) throw Exception('User not logged in');

  final response = await supabase
      .from('notes')
      .select()
      .eq('user_id', userId);

  return response;
}

/// Delete a note by its ID
Future<void> deleteNote(String noteId) async {
  final userId = supabase.auth.currentUser?.id;
  if (userId == null) throw Exception('User not logged in');

  await supabase
      .from('notes')
      .delete()
      .eq('id', noteId)
      .eq('user_id', userId); // Ensures user can only delete their own notes
}