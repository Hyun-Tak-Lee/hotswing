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
        isLandscape: MediaQuery.orientationOf(context) == Orientation.landscape,
        onPlayerDrop: onPlayerDrop,
        onEditGroupName: (tabItem) =>
            _showEditGroupNameDialog(context, tabItem),
      ),
    );
  }

  /// 대기 선수를 한 번만 순회하여 이름순 그룹 탭과 마지막 미할당 탭으로 분류합니다.
  List<WaitingTabItem> _createTabItems(
    PlayersProvider playersProvider,
    List<Player> players,
  ) {
    final groupedPlayers = <String, List<Player>>{};
    final ungroupedPlayers = <Player>[];
    for (final player in players) {
      final label = playersProvider.getGroupInfo(player.id)?.label;
      if (label == null) {
        ungroupedPlayers.add(player);
      } else {
        (groupedPlayers[label] ??= []).add(player);
      }
    }

    return [
      for (final label in groupedPlayers.keys.toList()..sort())
        WaitingTabItem(
          label: label,
          isGroup: true,
          players: groupedPlayers[label]!,
        ),
      WaitingTabItem(label: '미할당', isGroup: false, players: ungroupedPlayers),
    ];
  }

  void _showEditGroupNameDialog(BuildContext context, WaitingTabItem tabItem) {
    final playersProvider = context.read<PlayersProvider>();

    final matchingPlayers = playersProvider.players.values.where((p) {
      final info = playersProvider.getGroupInfo(p.id);
      return info != null && info.label == tabItem.label;
    }).toList();

    if (matchingPlayers.isEmpty) return;

    final firstPlayer = matchingPlayers.first;
    final groupInfo = playersProvider.getGroupInfo(firstPlayer.id);
    final groupMembers = matchingPlayers.map((p) => p.id).toList();

    EditGroupNameDialog.show(
      context: context,
      currentLabel: tabItem.label,
      defaultLabel: tabItem.label,
      groupMembers: groupMembers,
      groupColor: groupInfo?.color ?? context.baseColors.primaryAccent,
    );
  }
}
