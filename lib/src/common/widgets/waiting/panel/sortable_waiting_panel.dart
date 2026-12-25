import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_delete_overlay.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_layout.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/repository/shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

/// 정렬된 대기 플레이어 목록으로 패널 본문을 생성하는 빌더.
typedef WaitingPlayersBuilder =
    Widget Function(BuildContext context, List<Player> players);

/// 개인전과 교류전 대기 패널이 공유하는 정렬 헤더, 배정 해제 오버레이 위젯.
///
/// 선택한 정렬 기준은 저장되어 두 화면에서 함께 사용됩니다.
class SortableWaitingPanel extends StatefulWidget {
  /// 드래그 중인 플레이어를 대기 패널로 삭제/해제할 때 표시할 오버레이 활성화 여부.
  final bool showDeleteOverlay;

  /// 플레이어 드롭 시 호출되는 콜백.
  final PlayerDropCallback onPlayerDrop;

  /// 패널 최대 높이. null이면 주어진 영역을 모두 사용합니다.
  final double? maxHeight;

  /// 대기 플레이어 목록 본문 빌더.
  final WaitingPlayersBuilder builder;

  /// [SortableWaitingPanel] 생성자.
  const SortableWaitingPanel({
    super.key,
    required this.showDeleteOverlay,
    required this.onPlayerDrop,
    this.maxHeight,
    required this.builder,
  });

  @override
  State<SortableWaitingPanel> createState() => _SortableWaitingPanelState();
}

class _SortableWaitingPanelState extends State<SortableWaitingPanel> {
  SortCriterion? _sortCriterion;

  @override
  void initState() {
    super.initState();
    _loadSortCriterion();
  }

  @override
  Widget build(BuildContext context) {
    final sortCriterion = _sortCriterion;
    if (sortCriterion == null) {
      return const SizedBox.shrink();
    }
    final players = context.watch<PlayersProvider>().getSortedUnassignedPlayers(
      criterion: sortCriterion,
      ascending: true,
    );
    final maxHeight = widget.maxHeight;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          constraints: maxHeight != null
              ? BoxConstraints(maxHeight: maxHeight)
              : null,
          child: Center(
            child: FractionallySizedBox(
              child: WaitingPanelLayout(
                isLandscape:
                    MediaQuery.of(context).orientation == Orientation.landscape,
                count: players.length,
                sortCriterion: sortCriterion,
                onSortSelected: _onSortSelected,
                child: widget.builder(context, players),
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

  Future<void> _loadSortCriterion() async {
    final saved = await SharedProvider().getString(
      PlayerConstants.waitingSortCriterionKey,
    );
    if (!mounted) return;
    setState(() {
      _sortCriterion = saved == 'name'
          ? SortCriterion.name
          : SortCriterion.played;
    });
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
