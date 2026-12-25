import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/court_sections_view.dart';
import 'package:hotswing/src/common/widgets/courts/court_view_selector.dart';
import 'package:hotswing/src/common/widgets/courts/standby/standby_court_sections_view.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/enums/widget_feature.dart';

/// 경기/대기 코트 선택기와 선택된 코트 목록을 화면 방향에 맞게 표시하는 위젯.
class MatchCourtSection extends StatelessWidget {
  final CourtViewSection selectedView;
  final ValueChanged<CourtViewSection> onViewChanged;

  /// 교류전 매칭 규칙 사용 여부.
  final bool isClubMatch;
  final bool isFullScreen;
  final VoidCallback? onExitFullScreen;
  final VoidCallback onCourtPlayerDragStarted;
  final VoidCallback onCourtPlayerDragEnded;
  final PlayerDropCallback onPlayerDrop;

  const MatchCourtSection({
    super.key,
    required this.selectedView,
    required this.onViewChanged,
    required this.isClubMatch,
    required this.isFullScreen,
    required this.onExitFullScreen,
    required this.onCourtPlayerDragStarted,
    required this.onCourtPlayerDragEnded,
    required this.onPlayerDrop,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final courtView = switch (selectedView) {
      CourtViewSection.assignedView => CourtSectionsView(
        onCourtPlayerDragStarted: onCourtPlayerDragStarted,
        onCourtPlayerDragEnded: onCourtPlayerDragEnded,
        onPlayerDrop: onPlayerDrop,
        isClubMatch: isClubMatch,
        isFullScreen: isFullScreen,
        onExitFullScreen: onExitFullScreen,
      ),
      CourtViewSection.standbyView => StandbyCourtSectionsView(
        onCourtPlayerDragStarted: onCourtPlayerDragStarted,
        onCourtPlayerDragEnded: onCourtPlayerDragEnded,
        onPlayerDrop: onPlayerDrop,
        isClubMatch: isClubMatch,
        isFullScreen: isFullScreen,
        onExitFullScreen: onExitFullScreen,
      ),
    };

    final courtViewSelector = CourtViewSelector(
      selectedView: selectedView,
      onSelectionChanged: onViewChanged,
      isLandscape: isLandscape,
      // 모바일 세로 전체화면: 선택기 옆에 종료 버튼 표시 (가로 모드는 코트 목록 맨 앞 컨트롤 바 사용)
      onExitFullScreen: !ResponsiveUtils.isTablet(context) && isFullScreen
          ? onExitFullScreen
          : null,
    );

    if (isLandscape) {
      return Stack(
        children: [
          Positioned.fill(child: courtView),
          Positioned(
            top: 0,
            bottom: 0,
            right: 8.0,
            child: Center(child: courtViewSelector),
          ),
        ],
      );
    }

    return Column(
      children: [
        courtViewSelector,
        Expanded(child: courtView),
      ],
    );
  }
}
