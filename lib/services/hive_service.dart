import 'package:hive_flutter/hive_flutter.dart';
import '../../models/note_model.dart';

class HiveService {
  static const String notesBoxName = 'notes';
  
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteModelAdapter());
    }
    
    // Open boxes
    await Hive.openBox<NoteModel>(notesBoxName);
  }
  
  static Box<NoteModel> get notesBox => Hive.box<NoteModel>(notesBoxName);
  
  static Future<void> close() async {
    await Hive.close();
  }
}
