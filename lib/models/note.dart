import 'package:freezed_annotation/freezed_annotation.dart';

part 'note.freezed.dart';
part 'note.g.dart';

@freezed
/// Model class representing a Note
class Note with _$Note {
  /// Factory constructor for Note
  const factory Note({
    required String id,
    required String title,
    required String content,
    required DateTime createdAt,
    required String userId,

    @Default(false) bool isPinned,

    /// Stored as HEX string (e.g. #ffffffff)
    @Default('#ffffffff') String color,
  }) = _Note;
/// Factory method to create Note from JSON
  factory Note.fromJson(Map<String, dynamic> json) =>
      _$NoteFromJson(json);
}
