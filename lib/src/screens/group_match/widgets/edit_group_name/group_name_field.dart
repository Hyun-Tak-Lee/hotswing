import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';

/// 그룹 이름 입력 필드 위젯.
class GroupNameField extends StatelessWidget {
  final TextEditingController controller;
  final Color groupColor;
  final bool canClear;
  final String? errorText;
  final VoidCallback onSubmitted;

  const GroupNameField({
    super.key,
    required this.controller,
    required this.groupColor,
    required this.canClear,
    required this.errorText,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;

    return TextField(
      controller: controller,
      autofocus: true,
      maxLength: PlayerConstants.maxGroupNameLength,
      style: TextStyle(
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        color: baseColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: '새 그룹 이름',
        labelStyle: TextStyle(fontSize: 13.0, color: baseColors.textSecondary),
        errorText: errorText,
        hintText: '예: 청팀, 불꽃, 1조',
        hintStyle: TextStyle(
          fontSize: 13.0,
          color: baseColors.textSecondary.withValues(alpha: 0.6),
        ),
        prefixIcon: Icon(
          Icons.label_outline_rounded,
          size: 20,
          color: groupColor,
        ),
        suffixIcon: canClear
            ? IconButton(
                icon: const Icon(Icons.cancel, size: 18),
                color: baseColors.textSecondary,
                onPressed: () => controller.clear(),
              )
            : null,
        filled: true,
        fillColor: playerColors.playerInputFill,
        counterStyle: TextStyle(
          fontSize: 11.0,
          color: baseColors.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14.0,
          vertical: 12.0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: baseColors.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(color: groupColor, width: 1.8),
        ),
      ),
      onSubmitted: (_) => onSubmitted(),
    );
  }
}
