import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/constants/constants.dart';
import '../../models/note_model.dart';

class NoteCard extends StatefulWidget {
  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onPinTap;
  final VoidCallback? onDeleteTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.onPinTap,
    this.onDeleteTap,
  });

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }

  void _onLongPress() {
    HapticFeedback.mediumImpact();
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noteColor = AppColors.noteColors[widget.note.colorIndex];
    final isLightColor = noteColor.computeLuminance() > 0.5;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onLongPress: _onLongPress,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: AppSizes.animFast,
              decoration: BoxDecoration(
                color: noteColor,
                borderRadius: AppSizes.borderRadiusL,
                boxShadow: [
                  BoxShadow(
                    color: _isPressed 
                        ? noteColor.withValues(alpha: 0.4)
                        : AppColors.shadow.withValues(alpha: 0.1),
                    blurRadius: _isPressed ? 20 : 10,
                    offset: Offset(0, _isPressed ? 8 : 4),
                    spreadRadius: _isPressed ? 2 : 0,
                  ),
                ],
                border: _isPressed
                    ? Border.all(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        width: 2,
                      )
                    : null,
              ),
              child: Stack(
                children: [
                  // Shimmer effect on long press
                  if (_isPressed)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: AppSizes.borderRadiusL,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.1),
                              Colors.transparent,
                              Colors.white.withValues(alpha: 0.05),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          widget.note.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isLightColor
                                ? AppColors.textPrimary
                                : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSizes.paddingS),
                        // Content preview
                        Expanded(
                          child: Text(
                            widget.note.content,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isLightColor
                                  ? AppColors.textSecondary
                                  : Colors.white70,
                              height: 1.4,
                            ),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingS),
                        // Date
                        Text(
                          _formatDate(widget.note.updatedAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isLightColor
                                ? AppColors.textLight
                                : Colors.white54,
                            fontSize: AppSizes.fontXS,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Pin indicator
                  if (widget.note.isPinned)
                    Positioned(
                      top: AppSizes.paddingS,
                      right: AppSizes.paddingS,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isLightColor
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 16,
                          color: isLightColor
                              ? AppColors.primary
                              : Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return AppStrings.justNow;
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} ${AppStrings.minutesAgo}';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} ${AppStrings.hoursAgo}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${AppStrings.daysAgo}';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
