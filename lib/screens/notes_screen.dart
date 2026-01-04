// ignore_for_file: lines_longer_than_80_chars

import 'package:flutter/material.dart';
import 'package:flutter_notes_app_week7/domains/notes/auth/auth_provider.dart';
import 'package:flutter_notes_app_week7/domains/notes/auth/auth_service.dart';
import 'package:flutter_notes_app_week7/domains/notes/notes_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
/// Convert Color to HEX string
String colorToHex(Color color) {
  final argb = color.toARGB32();
  return '#${argb.toRadixString(16).padLeft(8, '0')}';
}
/// Convert HEX string to Color
Color hexToColor(String hex) {
  return Color(int.parse(hex.replaceFirst('#', '0xff')));
}

/// NotesScreen
class NotesScreen extends ConsumerStatefulWidget {
  /// Creates a [NotesScreen] widget.
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  // ---------- ADD NOTE DIALOG ----------
  Future<void> _openAddNoteDialog() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    var pinned = false;
    var selectedColor = _noteColors.first;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Note', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(labelText: 'Content'),
                  maxLines: 3,
                ),
                CheckboxListTile(
                  value: pinned,
                  title: const Text('Pin note'),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => pinned = v);
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in _noteColors)
                      GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = c),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: c,
                          child: selectedColor == c ? const Icon(Icons.check, size: 16) : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
          ],
        ),
      ),
    );

    if (confirmed ?? false) {
      await ref.read(notesNotifierProvider.notifier).addNote(
            title: titleController.text.trim(),
            content: contentController.text.trim(),
            color: colorToHex(selectedColor),
            isPinned: pinned,
          );
    }
  }

  // ---------- EDIT NOTE DIALOG ----------
  Future<void> _editNote({
    required String id,
    required String title,
    required String content,
    required bool isPinned,
    required String colorHex,
  }) async {
    final titleController = TextEditingController(text: title);
    final contentController = TextEditingController(text: content);
    var pinned = isPinned;
    var selectedColor = hexToColor(colorHex);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Note', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(labelText: 'Content'),
                  maxLines: 3,
                ),
                CheckboxListTile(
                  value: pinned,
                  title: const Text('Pin note'),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => pinned = v);
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in _noteColors)
                      GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = c),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: c,
                          child: selectedColor == c ? const Icon(Icons.check, size: 16) : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (confirmed ?? false) {
      await ref.read(notesNotifierProvider.notifier).updateNote(
            id: id,
            title: titleController.text.trim(),
            content: contentController.text.trim(),
            isPinned: pinned,
            color: colorToHex(selectedColor),
          );
    }
  }

  // ---------- DELETE ----------
  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Move to Dustbin'),
        content: const Text('Do you want to delete this note?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      await ref.read(notesNotifierProvider.notifier).deleteNote(id);
    }
  }

  // ---------- LOGOUT ----------
  Future<void> _logout() async {
    final authService = ref.read<AuthService>(authServiceProvider);
    await authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final notesState = ref.watch(notesNotifierProvider);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 205, 205, 254),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('My Notes', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 249, 204, 242),
        elevation: 6,
        onPressed: _openAddNoteDialog,
        child: const Icon(Icons.add, color: Colors.blue),
      ),
      body: notesState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (notes) {
          if (notes.isEmpty) return const Center(child: Text('Tap + to add your first note'));

          final sorted = [...notes]..sort((a, b) {
              if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
              return b.createdAt.compareTo(a.createdAt);
            });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sorted.length,
            itemBuilder: (_, i) {
              final note = sorted[i];

              return Card(
                color: hexToColor(note.color),
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: note.isPinned ? const Icon(Icons.push_pin) : null,
                  title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(note.content),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit button (sky blue pen)
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.lightBlue),
                        onPressed: () => _editNote(
                          id: note.id,
                          title: note.title,
                          content: note.content,
                          isPinned: note.isPinned,
                          colorHex: note.color,
                        ),
                      ),
                      // Delete button
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(note.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Predefined note colors
final _noteColors = [
  const Color.fromARGB(255, 242, 212, 114),
  const Color.fromARGB(255, 184, 211, 186),
  const Color.fromARGB(255, 185, 212, 231),
  const Color.fromARGB(255, 201, 149, 157),
];
