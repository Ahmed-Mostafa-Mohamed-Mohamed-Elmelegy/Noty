import 'package:flutter/material.dart';
import '../../core/constants/constants.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final int maxLines;
  final bool autofocus;
  final TextInputType keyboardType;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final EdgeInsetsGeometry? contentPadding;
  final bool expands;
  final TextAlignVertical? textAlignVertical;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool showBorder;
  final Color? fillColor;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.maxLines = 1,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
    this.textStyle,
    this.hintStyle,
    this.contentPadding,
    this.expands = false,
    this.textAlignVertical,
    this.focusNode,
    this.onChanged,
    this.showBorder = false,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLines: expands ? null : maxLines,
      expands: expands,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textAlignVertical: textAlignVertical ?? TextAlignVertical.top,
      style: textStyle ?? theme.textTheme.bodyLarge,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        hintStyle: hintStyle ?? theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.textLight,
        ),
        fillColor: fillColor ?? Colors.transparent,
        filled: true,
        border: showBorder ? null : InputBorder.none,
        enabledBorder: showBorder ? null : InputBorder.none,
        focusedBorder: showBorder ? null : InputBorder.none,
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
          vertical: AppSizes.paddingS,
        ),
      ),
    );
  }
}
