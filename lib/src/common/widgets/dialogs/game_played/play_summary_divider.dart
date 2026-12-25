import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';

/// 요약 카드의 통계 항목 사이 세로 구분선 위젯.
class PlaySummaryDivider extends StatelessWidget {
  const PlaySummaryDivider({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    return Container(height: isTablet ? 28.0 : 24.0, width: 1.2, color: color);
  }
}
