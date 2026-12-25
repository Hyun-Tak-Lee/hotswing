import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/court_fullscreen_control_bar.dart';

/// 기기 크기와 방향에 따라 코트 영역과 대기 패널을 배치하는 위젯.
///
/// 모바일 크기에서는 코트 영역만 표시합니다.
class MatchLayout extends StatelessWidget {
  final Widget courtSection;
  final Widget waitingPanel;
  final bool isFullScreen;
  final VoidCallback? onExitFullScreen;

  const MatchLayout({
    super.key,
    required this.courtSection,
    required this.waitingPanel,
    required this.isFullScreen,
    required this.onExitFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final isTablet = ResponsiveUtils.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      padding: EdgeInsets.only(top: isTablet ? 8.0 : 4.0),
      child: !isTablet
          ? RepaintBoundary(child: courtSection)
          : isLandscape
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 2, child: RepaintBoundary(child: courtSection)),
                Divider(height: 1.0, color: courtColors.homeDivider),
                Expanded(flex: 1, child: RepaintBoundary(child: waitingPanel)),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 2, child: RepaintBoundary(child: courtSection)),
                VerticalDivider(width: 1.0, color: courtColors.homeDivider),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      // 태블릿 세로 전체화면: 대기 패널 위에 종료 컨트롤 바 표시
                      if (isFullScreen && onExitFullScreen != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5.0),
                          child: CourtFullscreenControlBar(
                            isLandscape: false,
                            isTablet: isTablet,
                            onExitFullScreen: onExitFullScreen!,
                          ),
                        ),
                      Expanded(child: RepaintBoundary(child: waitingPanel)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
