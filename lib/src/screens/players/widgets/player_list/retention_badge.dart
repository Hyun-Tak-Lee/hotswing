import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 미활동 멤버 정리까지 남은 일수(D-n)를 표시하는 배지 위젯.
class RetentionBadge extends StatelessWidget {
  final int remainingDays;

  const RetentionBadge({super.key, required this.remainingDays});

  @override
  Widget build(BuildContext context) {
    final displayDays = remainingDays < 0 ? 0 : remainingDays;
    final color = context.playerColors.genderTag;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.0),
      ),
      child: Text(
        'D-$displayDays',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
