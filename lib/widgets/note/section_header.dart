import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/constants.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final IconData? icon;

  const SectionHeader({
    super.key,
    required this.title,
    this.count = 0,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSizes.paddingM,
        bottom: AppSizes.paddingS,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSizes.paddingS),
          ],
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: AppSizes.fontM,
              fontWeight: FontWeight.w600,
              color: theme.brightness == Brightness.dark
                  ? AppColors.textLight
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingS),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingS,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: AppSizes.borderRadiusS,
            ),
            child: Text(
              count.toString(),
              style: GoogleFonts.poppins(
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
