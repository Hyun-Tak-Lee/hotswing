import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_header.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_landscape_header.dart';
import 'package:hotswing/src/enums/widget_feature.dart';

/// 화면 방향에 따라 대기 패널의 헤더와 목록([child])을 배치하는 레이아웃 위젯.
class WaitingPanelLayout extends StatelessWidget {
  final bool isLandscape;
  final int count;
  final SortCriterion sortCriterion;
  final ValueChanged<SortCriterion> onSortSelected;
  final Widget child;

  const WaitingPanelLayout({
    super.key,
    required this.isLandscape,
    required this.count,
    required this.sortCriterion,
    required this.onSortSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);

    if (isLandscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          const SizedBox(width: 8.0),
          WaitingPanelLandscapeHeader(
            isTablet: isTablet,
            count: count,
            sortCriterion: sortCriterion,
            onSortSelected: onSortSelected,
          ),
        ],
      );
    }

    return Column(
      children: [
        WaitingPanelHeader(
          isTablet: isTablet,
          count: count,
          sortCriterion: sortCriterion,
          onSortSelected: onSortSelected,
        ),
        SizedBox(height: isTablet ? 8.0 : 4.0),
        Expanded(child: child),
      ],
    );
  }
}
