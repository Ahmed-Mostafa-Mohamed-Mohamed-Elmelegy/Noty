import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/note_repository.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository _repository;
  final Uuid _uuid = const Uuid();

  List<NoteModel> _notes = [];
  List<NoteModel> _filteredNotes = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _error;

  NoteProvider(this._repository) {
    loadNotes();
  }

  // Getters
  List<NoteModel> get notes => _filteredNotes;
  List<NoteModel> get pinnedNotes => _filteredNotes.where((n) => n.isPinned).toList();
  List<NoteModel> get unpinnedNotes => _filteredNotes.where((n) => !n.isPinned).toList();
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get error => _error;
  bool get hasNotes => _notes.isNotEmpty;

  // Load all notes
  Future<void> loadNotes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = await _repository.getAllNotes();
      _applySearch();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new note
  Future<bool> createNote({
    required String title,
    required String content,
    int colorIndex = 0,
  }) async {
    try {
      final note = NoteModel(
        id: _uuid.v4(),
        title: title,
        content: content,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        colorIndex: colorIndex,
        isPinned: false,
      );

      await _repository.createNote(note);
      await loadNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update an existing note
  Future<bool> updateNote({
    required String id,
    required String title,
    required String content,
    int? colorIndex,
  }) async {
    try {
      final existingNote = await _repository.getNoteById(id);
      if (existingNote == null) return false;

      final updatedNote = existingNote.copyWith(
        title: title,
        content: content,
        colorIndex: colorIndex ?? existingNote.colorIndex,
        updatedAt: DateTime.now(),
      );

      await _repository.updateNote(updatedNote);
      await loadNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete a note
  Future<bool> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id);
      await loadNotes();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Toggle pin status
  Future<void> togglePin(String id) async {
    try {
      await _repository.togglePin(id);
      await loadNotes();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Search notes
  void searchNotes(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredNotes = List.from(_notes);
    } else {
      final queryLower = _searchQuery.toLowerCase();
      _filteredNotes = _notes.where((note) {
        return note.title.toLowerCase().contains(queryLower) ||
            note.content.toLowerCase().contains(queryLower);
      }).toList();
    }
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _applySearch();
    notifyListeners();
  }

  // Get note by ID
  NoteModel? getNoteById(String id) {
    try {
      return _notes.firstWhere((note) => note.id == id);
    } catch (e) {
      return null;
    }
  }
}
