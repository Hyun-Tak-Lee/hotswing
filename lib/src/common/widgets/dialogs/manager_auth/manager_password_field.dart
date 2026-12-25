import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 관리자 인증 비밀번호 입력 필드 위젯.
class ManagerPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? errorText;
  final bool isVerifying;
  final VoidCallback onSubmitted;

  const ManagerPasswordField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.errorText,
    required this.isVerifying,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final formColors = context.formColors;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return TextField(
      controller: controller,
      obscureText: true,
      autofocus: true,
      readOnly: isVerifying,
      style: TextStyle(color: baseColors.textPrimary),
      decoration: InputDecoration(
        labelText: '비밀번호',
        labelStyle: TextStyle(color: baseColors.textSecondary),
        hintText: hintText,
        hintStyle: TextStyle(color: baseColors.textSecondary),
        errorText: errorText,
        prefixIcon: Icon(Icons.lock, color: baseColors.textSecondary),
        isDense: isLandscape,
        contentPadding: isLandscape
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: formColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: formColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: formColors.inputFocusBorder, width: 2),
        ),
        filled: true,
        fillColor: playerColors.playerInputFill,
      ),
      onSubmitted: (_) => onSubmitted(),
    );
  }
}
