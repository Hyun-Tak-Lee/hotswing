import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_panel_container.dart';
import 'package:hotswing/src/common/widgets/waiting/panel/waiting_player_list.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/group_waiting_tab_bar.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/waiting_tab_item.dart';

/// 그룹별 탭 바와 각 탭의 대기 플레이어 목록을 표시하는 위젯.
class GroupWaitingTabView extends StatelessWidget {
  final List<WaitingTabItem> tabItems;
  final bool isLandscape;
  final PlayerDropCallback onPlayerDrop;
  final ValueChanged<WaitingTabItem> onEditGroupName;

  const GroupWaitingTabView({
    super.key,
    required this.tabItems,
    required this.isLandscape,
    required this.onPlayerDrop,
    required this.onEditGroupName,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final isTablet = ResponsiveUtils.isTablet(context);

    return DefaultTabController(
      key: ValueKey(tabItems.length),
      length: tabItems.length,
      child: WaitingPanelContainer(
        child: Column(
          children: [
            GroupWaitingTabBar(
              tabItems: tabItems,
              isTablet: isTablet,
              onEditGroupName: onEditGroupName,
            ),
            Expanded(
              child: TabBarView(
                children: List.generate(tabItems.length, (index) {
                  final tabItem = tabItems[index];

                  if (tabItem.players.isEmpty) {
                    return Center(
                      child: Text(
                        '대기 중인 멤버가 없습니다.',
                        style: TextStyle(
                          color: baseColors.textSecondary,
                          fontSize: isTablet ? 16.0 : 14.0,
                        ),
                      ),
                    );
                  }

                  return WaitingPlayerList(
                    players: tabItem.players,
                    sectionIdPrefix: 'unassigned_group_${tabItem.label}_',
                    isLandscape: isLandscape,
                    landscapeCardWidth: isTablet ? 200.0 : 160.0,
                    onPlayerDrop: onPlayerDrop,
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
