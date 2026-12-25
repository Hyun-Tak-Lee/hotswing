import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/sortable_waiting_panel.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/screens/group_match/widgets/edit_group_name/edit_group_name_dialog.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/group_waiting_tab_view.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/waiting_tab_item.dart';
import 'package:provider/provider.dart';

/// 단체전 화면에서 대기 중인 플레이어 목록 및 그룹별 탭을 표시하는 패널 위젯.
class GroupWaitingPlayersPanel extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final playersProvider = context.watch<PlayersProvider>();

    return SortableWaitingPanel(
      showDeleteOverlay: showDeleteOverlay,
      onPlayerDrop: onPlayerDrop,
      builder: (context, players) => GroupWaitingTabView(
        tabItems: _createTabItems(playersProvider, players),
        allUnassignedPlayers: players,
        isLandscape:
            MediaQuery.of(context).orientation == Orientation.landscape,
        onPlayerDrop: onPlayerDrop,
        onEditGroupName: (tabItem) =>
            _showEditGroupNameDialog(context, tabItem),
      ),
    );
  }

  /// 대기 중인 선수들의 그룹 라벨을 이름순으로 모아 탭을 만들고 마지막에 미할당 탭을 추가합니다.
  List<WaitingTabItem> _createTabItems(
    PlayersProvider playersProvider,
    List<Player> players,
  ) {
    final groupLabels =
        players
            .map((p) => playersProvider.getGroupInfo(p.id)?.label)
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();

    return [
      ...groupLabels.map(
        (g) => WaitingTabItem(label: g, type: 'group', groupLabel: g),
      ),
      WaitingTabItem(label: '미할당', type: 'individual'),
    ];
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
