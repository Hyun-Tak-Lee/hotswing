import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 설정 항목을 감싸는 카드 컨테이너 위젯.
class SettingCard extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final Widget child;

  const SettingCard({super.key, required this.margin, required this.child});

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: baseColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: baseColors.cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: baseColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: child,
      ),
    );
  }
}
