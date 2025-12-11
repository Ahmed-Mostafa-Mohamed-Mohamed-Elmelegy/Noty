import 'package:hive/hive.dart';
import '../models/note_model.dart';
import 'hive_service.dart';

abstract class NoteRepository {
  Future<List<NoteModel>> getAllNotes();
  Future<NoteModel?> getNoteById(String id);
  Future<void> createNote(NoteModel note);
  Future<void> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<void> togglePin(String id);
}

class NoteRepositoryImpl implements NoteRepository {
  Box<NoteModel> get _box => HiveService.notesBox;

  @override
  Future<List<NoteModel>> getAllNotes() async {
    final notes = _box.values.toList();
    // Sort: pinned first, then by updated date
    notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  @override
  Future<NoteModel?> getNoteById(String id) async {
    return _box.values.firstWhere(
      (note) => note.id == id,
      orElse: () => throw Exception('Note not found'),
    );
  }

  @override
  Future<void> createNote(NoteModel note) async {
    await _box.put(note.id, note);
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    await _box.put(note.id, note);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _box.delete(id);
  }

  @override
  Future<void> togglePin(String id) async {
    final note = await getNoteById(id);
    if (note != null) {
      final updatedNote = note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now(),
      );
      await updateNote(updatedNote);
    }
  }
}
