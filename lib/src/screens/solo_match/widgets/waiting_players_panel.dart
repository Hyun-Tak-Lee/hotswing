import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/sortable_waiting_panel.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_container.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_player_list.dart';

/// 개인전 화면에서 대기 중인 플레이어 전체 목록을 표시하는 패널 위젯.
class WaitingPlayersPanel extends StatelessWidget {
  /// 드래그 중인 플레이어를 대기 패널로 삭제/해제할 때 표시할 오버레이 활성화 여부.
  final bool showDeleteOverlay;

  /// 플레이어 드롭 시 호출되는 콜백.
  final PlayerDropCallback onPlayerDrop;

  /// [WaitingPlayersPanel] 생성자.
  const WaitingPlayersPanel({
    super.key,
    required this.showDeleteOverlay,
    required this.onPlayerDrop,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    final screenSize = MediaQuery.of(context).size;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return SortableWaitingPanel(
      showDeleteOverlay: showDeleteOverlay,
      onPlayerDrop: onPlayerDrop,
      // 가로 모드일 때 화면 전체 세로 높이에 비례하는 패널 최대 높이 지정
      maxHeight: isLandscape
          ? screenSize.height * (isTablet ? 0.25 : 0.22)
          : null,
      builder: (context, players) => WaitingPanelContainer(
        child: WaitingPlayerList(
          players: players,
          sectionIdPrefix: 'unassigned_',
          isLandscape: isLandscape,
          // 가로 모드일 때 화면 전체 너비에 비례하는 카드 가로폭 지정
          landscapeCardWidth: screenSize.width * (isTablet ? 0.16 : 0.28),
          onPlayerDrop: onPlayerDrop,
        ),
      ),
    );
  }
}
