import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/screens/main/widgets/menu/right_side/right_side_menu_header.dart';
import 'package:hotswing/src/screens/main/widgets/menu/right_side/reset_player_stats_tile.dart';

/// 메인 화면 우측 서랍(Drawer) 옵션 메뉴 위젯.
class RightSideMenu extends StatelessWidget {
  /// [RightSideMenu] 생성자.
  const RightSideMenu({super.key, required this.isMobileSize});

  /// 모바일 화면 크기 여부.
  final bool isMobileSize;

  @override
  Widget build(BuildContext context) {
    final isMobile = isMobileSize || ResponsiveUtils.isMobile(context);
    final isTablet = ResponsiveUtils.isTablet(context);

    final drawerWidth = isMobile
        ? MediaQuery.of(context).size.width * 0.75
        : MediaQuery.of(context).size.width * 0.55;

    return Drawer(
      width: drawerWidth,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: 2, // 0: Header, 1: 플레이 횟수 초기화
        itemBuilder: (context, index) {
          if (index == 0) {
            return RightSideMenuHeader(isMobile: isMobile, isTablet: isTablet);
          }
          return ResetPlayerStatsTile(isMobile: isMobile, isTablet: isTablet);
        },
      ),
    );
  }
}
