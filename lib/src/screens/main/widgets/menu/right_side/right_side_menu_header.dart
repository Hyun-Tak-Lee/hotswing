import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 우측 서랍 메뉴의 헤더 위젯.
class RightSideMenuHeader extends StatelessWidget {
  /// [RightSideMenuHeader] 생성자.
  const RightSideMenuHeader({
    super.key,
    required this.isMobile,
    required this.isTablet,
  });

  /// 모바일 화면 크기 여부.
  final bool isMobile;

  /// 태블릿 화면 크기 여부.
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final double headerHeight = isTablet ? 160.0 : 110.0;
    final double titleFontSize = isTablet ? 22.0 : 17.0;
    final double iconSize = isTablet ? 26.0 : 20.0;

    return SizedBox(
      height: headerHeight,
      child: DrawerHeader(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [baseColors.gradientStart, baseColors.gradientEnd],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.tune_rounded,
              size: iconSize,
              color: baseColors.textPrimary,
            ),
            const SizedBox(width: 8.0),
            Text(
              '옵션',
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: baseColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
