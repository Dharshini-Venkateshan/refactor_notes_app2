import 'package:flutter_notes_app_week7/models/note.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
/// Service class to interact with Supabase for note operations
class NotesService {
  /// Creates an instance of [NotesService].
  NotesService(this._client);

  final SupabaseClient _client;

  static const _table = 'notes';

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    return user.id;
  }
/// Fetch notes for the current user
  Future<List<Note>> fetchNotes() async {
    final response = await _client
        .from(_table)
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    final rows = response as List<dynamic>;

    return rows
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList();
  }
/// Add a new note for the current user
  Future<void> addNote({
    required String title,
    required String content,
    bool isPinned = false,
    String color = '#ffffffff',
  }) async {
    await _client.from(_table).insert({
      'title': title,
      'content': content,
      'user_id': _userId,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'is_pinned': isPinned,
      'color': color,
    });
  }
/// Delete a note by id for the current user
  Future<void> deleteNote(String id) async {
    await _client
        .from(_table)
        .delete()
        .eq('id', id)
        .eq('user_id', _userId);
  }
/// Update an existing note for the current user
  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
    bool? isPinned,
    String? color,
  }) async {
    final data = {
      'title': title,
      'content': content,
      if (isPinned != null) 'is_pinned': isPinned,
      if (color != null) 'color': color,
    };

    await _client
        .from(_table)
        .update(data)
        .eq('id', id)
        .eq('user_id', _userId);
  }
}
