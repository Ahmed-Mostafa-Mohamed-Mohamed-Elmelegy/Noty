import 'package:flutter/material.dart';
import '../../core/constants/constants.dart';
import '../../models/note_model.dart';
import 'note_card.dart';

class NotesGrid extends StatelessWidget {
  final List<NoteModel> notes;
  final Function(NoteModel) onNoteTap;
  final Function(NoteModel)? onNoteLongPress;

  const NotesGrid({
    super.key,
    required this.notes,
    required this.onNoteTap,
    this.onNoteLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppSizes.gridCrossAxisCount,
        crossAxisSpacing: AppSizes.gridSpacing,
        mainAxisSpacing: AppSizes.gridSpacing,
        childAspectRatio: AppSizes.gridChildAspectRatio,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteCard(
          note: note,
          onTap: () => onNoteTap(note),
          onLongPress: onNoteLongPress != null
              ? () => onNoteLongPress!(note)
              : null,
        );
      },
    );
  }
}
