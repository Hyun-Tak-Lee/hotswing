import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_delete_overlay.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_container.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_layout.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_player_list.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/repository/shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

/// 대기 중인 플레이어 목록 및 정렬 헤더를 표시하는 패널 위젯.
class WaitingPlayersPanel extends StatefulWidget {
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
  State<WaitingPlayersPanel> createState() => _WaitingPlayersPanelState();
}

class _WaitingPlayersPanelState extends State<WaitingPlayersPanel> {
  SortCriterion? _sortCriterion;
  final bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    SharedProvider().getString(PlayerConstants.waitingSortCriterionKey).then((
      val,
    ) {
      if (mounted) {
        setState(() {
          _sortCriterion = val == 'name'
              ? SortCriterion.name
              : SortCriterion.played;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sortCriterion == null) {
      return const SizedBox.shrink();
    }
    final sortCriterion = _sortCriterion!;
    final isTablet = ResponsiveUtils.isTablet(context);
    final playersProvider = context.watch<PlayersProvider>();
    final playerList = playersProvider.getSortedUnassignedPlayers(
      criterion: sortCriterion,
      ascending: _sortAscending,
    );
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // 가로 모드일 때 화면 전체 너비에 비례하는 카드 가로폭 지정 (SizedBox용)
    final double cardWidth = isTablet
        ? (screenWidth * 0.16)
        : (screenWidth * 0.28);

    // 가로 모드일 때 화면 전체 세로 높이에 비례하는 패널 최대 높이 지정
    final double maxPanelHeight = isTablet
        ? (screenHeight * 0.25)
        : (screenHeight * 0.22);
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          constraints: isLandscape
              ? BoxConstraints(maxHeight: maxPanelHeight)
              : null,
          child: Center(
            child: FractionallySizedBox(
              child: WaitingPanelLayout(
                isLandscape: isLandscape,
                count: playerList.length,
                sortCriterion: sortCriterion,
                onSortSelected: _onSortSelected,
                child: WaitingPanelContainer(
                  child: WaitingPlayerList(
                    players: playerList,
                    sectionIdPrefix: 'unassigned_',
                    isLandscape: isLandscape,
                    landscapeCardWidth: cardWidth,
                    onPlayerDrop: widget.onPlayerDrop,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.showDeleteOverlay)
          Positioned.fill(
            child: WaitingDeleteOverlay(onPlayerDrop: widget.onPlayerDrop),
          ),
      ],
    );
  }

  void _onSortSelected(SortCriterion newValue) {
    if (_sortCriterion != newValue) {
      setState(() {
        _sortCriterion = newValue;
      });
    }
    SharedProvider().saveString(
      PlayerConstants.waitingSortCriterionKey,
      newValue.name,
    );
  }
}
