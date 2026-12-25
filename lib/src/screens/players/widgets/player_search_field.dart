import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 멤버 이름 검색 입력 필드 위젯.
class PlayerSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const PlayerSearchField({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;

    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: playerColors.playerSearchBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        style: TextStyle(color: baseColors.textPrimary),
        decoration: InputDecoration(
          hintText: '멤버 이름 검색',
          hintStyle: TextStyle(color: baseColors.textSecondary),
          prefixIcon: Icon(
            Icons.search,
            color: playerColors.playerHeaderFgVariant,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
