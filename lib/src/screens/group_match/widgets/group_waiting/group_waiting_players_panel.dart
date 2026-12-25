import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_delete_overlay.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_layout.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/repository/shared_preferences/shared_preferences.dart';
import 'package:hotswing/src/screens/group_match/widgets/edit_group_name/edit_group_name_dialog.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/group_waiting_tab_view.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/waiting_tab_item.dart';
import 'package:provider/provider.dart';

/// 단체전 화면에서 대기 중인 플레이어 목록 및 그룹별 탭을 표시하는 패널 위젯.
class GroupWaitingPlayersPanel extends StatefulWidget {
  /// 드래그 중인 플레이어를 대기 패널로 삭제/해제할 때 표시할 오버레이 활성화 여부.
  final bool showDeleteOverlay;

  /// 플레이어 드롭 시 호출되는 콜백.
  final PlayerDropCallback onPlayerDrop;

  /// [GroupWaitingPlayersPanel] 생성자.
  const GroupWaitingPlayersPanel({
    super.key,
    required this.showDeleteOverlay,
    required this.onPlayerDrop,
  });

  @override
  State<GroupWaitingPlayersPanel> createState() =>
      _GroupWaitingPlayersPanelState();
}

class _GroupWaitingPlayersPanelState extends State<GroupWaitingPlayersPanel> {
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
    final playersProvider = context.watch<PlayersProvider>();
    final allUnassignedPlayers = playersProvider.getSortedUnassignedPlayers(
      criterion: sortCriterion,
      ascending: _sortAscending,
    );
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // 1. 대기 참여자 중에서 존재하는 모든 그룹 라벨 수집
    final Set<String> activeGroups = {};
    for (var player in allUnassignedPlayers) {
      final info = playersProvider.getGroupInfo(player.id);
      if (info != null) {
        activeGroups.add(info.label);
      }
    }
    final sortedGroups = activeGroups.toList()..sort();

    // 2. 동적 탭 리스트 생성
    final List<WaitingTabItem> tabItems = [
      ...sortedGroups.map(
        (g) => WaitingTabItem(label: g, type: 'group', groupLabel: g),
      ),
      WaitingTabItem(label: '미할당', type: 'individual'),
    ];

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          child: Center(
            child: FractionallySizedBox(
              child: WaitingPanelLayout(
                isLandscape: isLandscape,
                count: allUnassignedPlayers.length,
                sortCriterion: sortCriterion,
                onSortSelected: _onSortSelected,
                child: GroupWaitingTabView(
                  tabItems: tabItems,
                  allUnassignedPlayers: allUnassignedPlayers,
                  isLandscape: isLandscape,
                  onPlayerDrop: widget.onPlayerDrop,
                  onEditGroupName: (tabItem) =>
                      _showEditGroupNameDialog(context, tabItem),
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

  void _showEditGroupNameDialog(BuildContext context, WaitingTabItem tabItem) {
    final playersProvider = context.read<PlayersProvider>();
    final groupLabel = tabItem.groupLabel ?? tabItem.label;

    final matchingPlayers = playersProvider.players.values.where((p) {
      final info = playersProvider.getGroupInfo(p.id);
      return info != null && info.label == groupLabel;
    }).toList();

    if (matchingPlayers.isEmpty) return;

    final firstPlayer = matchingPlayers.first;
    final groupInfo = playersProvider.getGroupInfo(firstPlayer.id);
    final groupMembers = matchingPlayers.map((p) => p.id).toList();

    EditGroupNameDialog.show(
      context: context,
      currentLabel: tabItem.label,
      defaultLabel: tabItem.groupLabel ?? tabItem.label,
      groupMembers: groupMembers,
      groupColor: groupInfo?.color ?? context.baseColors.primaryAccent,
    );
  }
}
