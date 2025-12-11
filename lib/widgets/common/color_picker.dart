import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/constants.dart';

class ColorPicker extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onColorSelected;
  final List<Color> colors;
  final bool showPreview;

  const ColorPicker({
    super.key,
    required this.selectedIndex,
    required this.onColorSelected,
    this.colors = AppColors.noteColors,
    this.showPreview = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Color preview card
        if (showPreview) ...[
          AnimatedContainer(
            duration: AppSizes.animMedium,
            curve: Curves.easeInOut,
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors[selectedIndex],
              borderRadius: AppSizes.borderRadiusL,
              boxShadow: [
                BoxShadow(
                  color: colors[selectedIndex].withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Preview',
                style: TextStyle(
                  color: colors[selectedIndex].computeLuminance() > 0.5
                      ? AppColors.textSecondary
                      : Colors.white70,
                  fontSize: AppSizes.fontM,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
        ],
        // Color options
        SizedBox(
          height: 56,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: colors.length,
            itemBuilder: (context, index) {
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onColorSelected(index);
                },
                child: AnimatedContainer(
                  duration: AppSizes.animFast,
                  curve: Curves.easeOut,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : AppSizes.paddingS,
                    right: index == colors.length - 1 ? 0 : AppSizes.paddingS,
                  ),
                  width: isSelected ? 48 : 40,
                  height: isSelected ? 48 : 40,
                  decoration: BoxDecoration(
                    color: colors[index],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textLight.withValues(alpha: 0.3),
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors[index].withValues(alpha: 0.5),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: AppColors.shadow.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: AnimatedSwitcher(
                    duration: AppSizes.animFast,
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('check'),
                            color: colors[index].computeLuminance() > 0.5
                                ? AppColors.textPrimary
                                : Colors.white,
                            size: 24,
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

