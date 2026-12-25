import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/waiting_tab_item.dart';

/// 교류전 대기 패널의 탭 목록을 표시하고, 선택된 그룹 탭에만 수정 아이콘을 제공하는 위젯.
class GroupWaitingTabBar extends StatelessWidget {
  final List<WaitingTabItem> tabItems;
  final bool isTablet;
  final void Function(WaitingTabItem tabItem) onEditGroupName;

  const GroupWaitingTabBar({
    super.key,
    required this.tabItems,
    required this.isTablet,
    required this.onEditGroupName,
  });

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);
    final baseColors = context.baseColors;

    return AnimatedBuilder(
      animation: tabController,
      builder: (context, _) {
        final selectedIndex = tabController.index;
        return TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: baseColors.primaryAccent,
          unselectedLabelColor: baseColors.textSecondary,
          indicatorColor: baseColors.primaryAccent,
          indicatorSize: TabBarIndicatorSize.label,
          dividerColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          tabs: List.generate(tabItems.length, (index) {
            final tabItem = tabItems[index];
            final isSelected = index == selectedIndex;
            final isEditableGroup = tabItem.isGroup;

            return Tab(
              child: GestureDetector(
                onLongPress: isEditableGroup
                    ? () => onEditGroupName(tabItem)
                    : null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${tabItem.label} (${tabItem.players.length})',
                      style: TextStyle(
                        fontSize: isTablet ? 15.0 : 13.0,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    if (isSelected && isEditableGroup) ...[
                      const SizedBox(width: 3.0),
                      GestureDetector(
                        onTap: () => onEditGroupName(tabItem),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Icon(
                            Icons.edit_outlined,
                            size: isTablet ? 14.0 : 12.0,
                            color: baseColors.primaryAccent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
