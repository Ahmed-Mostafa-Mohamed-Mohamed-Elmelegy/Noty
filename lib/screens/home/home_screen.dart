import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../core/constants/constants.dart';
import '../../models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/widgets.dart';
import '../note/add_edit_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<NoteProvider>(
          builder: (context, noteProvider, child) {
            return CustomScrollView(
              slivers: [
                // App Bar
                _buildAppBar(context),
                // Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.paddingM,
                      AppSizes.paddingS,
                      AppSizes.paddingM,
                      AppSizes.paddingM,
                    ),
                    child: SearchBarWidget(
                      controller: _searchController,
                      onChanged: (value) {
                        noteProvider.searchNotes(value);
                      },
                      onClear: () {
                        noteProvider.clearSearch();
                      },
                    ),
                  ),
                ),
                // Content
                if (noteProvider.isLoading)
                  const SliverFillRemaining(
                    child: LoadingIndicator(),
                  )
                else if (!noteProvider.hasNotes)
                  const SliverFillRemaining(
                    child: EmptyState(),
                  )
                else if (noteProvider.notes.isEmpty &&
                    noteProvider.searchQuery.isNotEmpty)
                  SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No results found',
                      subtitle: 'Try a different search term',
                    ),
                  )
                else
                  _buildNotesList(noteProvider),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    return SliverAppBar(
      floating: true,
      pinned: false,
      expandedHeight: 80,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(
          left: AppSizes.paddingM,
          bottom: AppSizes.paddingM,
        ),
        title: Text(
          AppStrings.myNotes,
          style: theme.appBarTheme.titleTextStyle,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            themeProvider.toggleTheme();
          },
          icon: AnimatedSwitcher(
            duration: AppSizes.animFast,
            child: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              key: ValueKey(themeProvider.isDarkMode),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.paddingS),
      ],
    );
  }

  Widget _buildNotesList(NoteProvider noteProvider) {
    final pinnedNotes = noteProvider.pinnedNotes;
    final unpinnedNotes = noteProvider.unpinnedNotes;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          // Pinned Section
          if (pinnedNotes.isNotEmpty) ...[
            SectionHeader(
              title: AppStrings.pinnedNotes,
              count: pinnedNotes.length,
              icon: Icons.push_pin_rounded,
            ),
            NotesGrid(
              notes: pinnedNotes,
              onNoteTap: _onNoteTap,
              onNoteLongPress: _showNoteOptions,
            ),
          ],
          // Other Notes Section
          if (unpinnedNotes.isNotEmpty) ...[
            SectionHeader(
              title: pinnedNotes.isNotEmpty ? AppStrings.otherNotes : '',
              count: unpinnedNotes.length,
            ),
            NotesGrid(
              notes: unpinnedNotes,
              onNoteTap: _onNoteTap,
              onNoteLongPress: _showNoteOptions,
            ),
          ],
          const SizedBox(height: 100),
        ]),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _onAddNote,
      icon: const Icon(Icons.add_rounded),
      label: const Text(AppStrings.addNote),
      elevation: 4,
    );
  }

  void _onAddNote() {
    Get.to(
      () => const AddEditNoteScreen(),
      transition: Transition.downToUp,
      duration: AppSizes.animMedium,
    );
  }

  void _onNoteTap(NoteModel note) {
    Get.to(
      () => AddEditNoteScreen(note: note),
      transition: Transition.rightToLeft,
      duration: AppSizes.animMedium,
    );
  }

  void _showNoteOptions(NoteModel note) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSizes.radiusXL),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSizes.paddingS),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textLight.withValues(alpha: 0.3),
                  borderRadius: AppSizes.borderRadiusS,
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              ListTile(
                leading: Icon(
                  note.isPinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  note.isPinned ? 'Unpin Note' : 'Pin Note',
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  noteProvider.togglePin(note.id);
                  Get.snackbar(
                    'Done',
                    note.isPinned
                        ? AppStrings.noteUnpinned
                        : AppStrings.notePinned,
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(AppSizes.paddingM),
                    borderRadius: AppSizes.radiusM,
                    backgroundColor: AppColors.primary,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 2),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.edit_rounded,
                  color: AppColors.info,
                ),
                title: Text(
                  AppStrings.editNote,
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _onNoteTap(note);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_rounded,
                  color: AppColors.error,
                ),
                title: Text(
                  AppStrings.deleteNote,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.error,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(note);
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + AppSizes.paddingM),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(NoteModel note) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    Get.defaultDialog(
      title: AppStrings.deleteNote,
      middleText: AppStrings.deleteNoteConfirm,
      textConfirm: AppStrings.delete,
      textCancel: AppStrings.cancel,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      onConfirm: () {
        Get.back();
        noteProvider.deleteNote(note.id);
        Get.snackbar(
          'Done',
          AppStrings.noteDeleted,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(AppSizes.paddingM),
          borderRadius: AppSizes.radiusM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      },
    );
  }
}
