import 'package:flutter_notes_app_week7/domains/notes/notes_service.dart';
import 'package:flutter_notes_app_week7/models/note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
/// Provider for NotesService
final notesServiceProvider = Provider(
  (ref) => NotesService(Supabase.instance.client),
);
/// StateNotifier to manage notes state
class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  /// 
  NotesNotifier(this._service) : super(const AsyncLoading()) {
    loadNotes();
  }

  final NotesService _service;
/// Load notes from the service
  Future<void> loadNotes() async {
    try {
      final notes = await _service.fetchNotes();
      state = AsyncData(notes);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
/// Add a new note
  Future<void> addNote({
    required String title,
    required String content,
    required bool isPinned, String color = '#ffffffff',
  }) async {
    await _service.addNote(
      title: title,
      content: content,
      color: color,
    );
    await loadNotes();
  }
/// Delete a note by id
  Future<void> deleteNote(String id) async {
    await _service.deleteNote(id);
    await loadNotes();
  }
/// Update an existing note
  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
    bool? isPinned,
    String? color,
  }) async {
    await _service.updateNote(
      id: id,
      title: title,
      content: content,
      isPinned: isPinned,
      color: color,
    );
    await loadNotes();
  }
}
/// Provider for NotesNotifier
final notesNotifierProvider =
    StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>(
  (ref) => NotesNotifier(ref.watch(notesServiceProvider)),
);
