import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../core/constants/constants.dart';
import '../../models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../widgets/widgets.dart';

class AddEditNoteScreen extends StatefulWidget {
  final NoteModel? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late int _selectedColorIndex;
  late AnimationController _colorAnimationController;
  late Animation<Color?> _colorAnimation;
  bool _isEditing = false;
  bool _hasChanges = false;
  bool _isInitialized = false;
  Color _currentColor = AppColors.noteColors[0];
  Color _previousColor = AppColors.noteColors[0];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.note != null;
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
    _selectedColorIndex = widget.note?.colorIndex ?? 0;
    _currentColor = AppColors.noteColors[_selectedColorIndex];
    _previousColor = _currentColor;

    _colorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _colorAnimation = ColorTween(
      begin: _currentColor,
      end: _currentColor,
    ).animate(CurvedAnimation(
      parent: _colorAnimationController,
      curve: Curves.easeInOut,
    ));

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only update system UI after dependencies are available
    if (!_isInitialized) {
      _isInitialized = true;
      _updateSystemUI();
    }
  }

  void _updateSystemUI() {
    if (!mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDark ? AppColors.backgroundDark : _currentColor;
    final isLightColor = backgroundColor.computeLuminance() > 0.5;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLightColor ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: backgroundColor,
      systemNavigationBarIconBrightness:
          isLightColor ? Brightness.dark : Brightness.light,
    ));
  }

  void _animateColorChange(int newIndex) {
    _previousColor = _currentColor;
    _currentColor = AppColors.noteColors[newIndex];

    _colorAnimation = ColorTween(
      begin: _previousColor,
      end: _currentColor,
    ).animate(CurvedAnimation(
      parent: _colorAnimationController,
      curve: Curves.easeInOut,
    ));

    _colorAnimationController.forward(from: 0);

    setState(() {
      _selectedColorIndex = newIndex;
      _hasChanges = true;
    });

    // Update status bar after a slight delay
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _updateSystemUI();
    });
  }

  void _onTextChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _colorAnimationController.dispose();
    // Reset system UI
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLightColor = _currentColor.computeLuminance() > 0.5;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: AnimatedBuilder(
        animation: _colorAnimation,
        builder: (context, child) {
          final animatedColor = _colorAnimation.value ?? _currentColor;
          return Container(
            color: isDark ? AppColors.backgroundDark : animatedColor,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: _buildAppBar(isLightColor, isDark),
              body: _buildBody(isLightColor, isDark),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isLightColor, bool isDark) {
    final iconColor = isDark
        ? AppColors.textDark
        : (isLightColor ? AppColors.textPrimary : Colors.white);

    return AppBar(
      backgroundColor: Colors.transparent,
      leading: IconButton(
        onPressed: _handleBackPress,
        icon: Icon(
          Icons.arrow_back_rounded,
          color: iconColor,
        ),
      ),
      title: AnimatedSwitcher(
        duration: AppSizes.animFast,
        child: Text(
          _isEditing ? AppStrings.editNote : AppStrings.addNote,
          key: ValueKey(_isEditing),
          style: TextStyle(
            color: iconColor,
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      centerTitle: true,
      actions: [
        // Color picker button with animated indicator
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              onPressed: _showColorPicker,
              icon: Icon(
                Icons.palette_rounded,
                color: iconColor,
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _currentColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _currentColor.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Save button
        Container(
          margin: const EdgeInsets.only(right: AppSizes.paddingS),
          child: IconButton(
            onPressed: _saveNote,
            style: IconButton.styleFrom(
              backgroundColor: iconColor.withValues(alpha: 0.1),
            ),
            icon: Icon(
              Icons.check_rounded,
              color: iconColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(bool isLightColor, bool isDark) {
    final textColor = isDark
        ? AppColors.textDark
        : (isLightColor ? AppColors.textPrimary : Colors.white);
    final hintColor = isDark
        ? AppColors.textLight
        : (isLightColor ? AppColors.textLight : Colors.white60);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
      child: Column(
        children: [
          // Title field
          CustomTextField(
            controller: _titleController,
            hintText: AppStrings.titleHint,
            autofocus: !_isEditing,
            textStyle: TextStyle(
              fontSize: AppSizes.fontXXL,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            hintStyle: TextStyle(
              fontSize: AppSizes.fontXXL,
              fontWeight: FontWeight.w600,
              color: hintColor,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          // Content field
          Expanded(
            child: CustomTextField(
              controller: _contentController,
              hintText: AppStrings.contentHint,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              textStyle: TextStyle(
                fontSize: AppSizes.fontL,
                color: textColor,
                height: 1.5,
              ),
              hintStyle: TextStyle(
                fontSize: AppSizes.fontL,
                color: hintColor,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingM,
                vertical: AppSizes.paddingS,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;

            return Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSizes.radiusXL),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textLight.withValues(alpha: 0.3),
                        borderRadius: AppSizes.borderRadiusS,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                  Text(
                    AppStrings.pickColor,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  ColorPicker(
                    selectedIndex: _selectedColorIndex,
                    showPreview: true,
                    onColorSelected: (index) {
                      setModalState(() {});
                      _animateColorChange(index);
                      HapticFeedback.selectionClick();
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(
                      height:
                          MediaQuery.of(context).padding.bottom + AppSizes.paddingM),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _handleBackPress() {
    if (_hasChanges &&
        (_titleController.text.isNotEmpty ||
            _contentController.text.isNotEmpty)) {
      _showDiscardDialog();
    } else {
      Get.back();
    }
  }

  void _showDiscardDialog() {
    Get.defaultDialog(
      title: 'Discard changes?',
      middleText: 'You have unsaved changes. Do you want to discard them?',
      textConfirm: AppStrings.discard,
      textCancel: AppStrings.cancel,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.error,
      onConfirm: () {
        Get.back();
        Get.back();
      },
    );
  }

  void _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      Get.snackbar(
        'Error',
        AppStrings.titleRequired,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(AppSizes.paddingM),
        borderRadius: AppSizes.radiusM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    bool success;

    if (_isEditing) {
      success = await noteProvider.updateNote(
        id: widget.note!.id,
        title: title,
        content: content,
        colorIndex: _selectedColorIndex,
      );
    } else {
      success = await noteProvider.createNote(
        title: title,
        content: content,
        colorIndex: _selectedColorIndex,
      );
    }

    if (success) {
      Get.back();
      Get.snackbar(
        'Done',
        _isEditing ? AppStrings.noteUpdated : AppStrings.noteCreated,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(AppSizes.paddingM),
        borderRadius: AppSizes.radiusM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Error',
        AppStrings.somethingWentWrong,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(AppSizes.paddingM),
        borderRadius: AppSizes.radiusM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }
}
