import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/screens/main/widgets/menu/left_side/left_side_menu.dart';
import 'package:hotswing/src/screens/main/widgets/menu/right_side/right_side_menu.dart';
import 'package:hotswing/src/screens/main/widgets/navigation/main_navigation_rail.dart';

/// 태블릿 및 가로 모드에서 좌측 내비게이션 레일을 사용하는 Scaffold 위젯.
class RailScaffold extends StatelessWidget {
  /// 화면 회전으로 레이아웃이 바뀌어도 Scaffold 상태를 유지하기 위한 키.
  final GlobalKey<ScaffoldState> scaffoldKey;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// 전체 화면 버튼 콜백. 코트 화면이 아니면 null이며 버튼이 표시되지 않습니다.
  final VoidCallback? onEnterFullScreen;
  final Widget child;

  const RailScaffold({
    super.key,
    required this.scaffoldKey,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onEnterFullScreen,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final gradientColors = [baseColors.gradientStart, baseColors.gradientEnd];
    final contentBgColor = baseColors.contentBg;
    final iconColor = baseColors.menuIcon;
    final isTablet = ResponsiveUtils.isTablet(context);
    final isMobileSize = !isTablet;

    final double headerButtonWidth = isTablet ? 72.0 : 56.0;
    final double headerIconSize = isTablet ? 30.0 : 26.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: SafeArea(
        top: false, // 상단은 AppBar가 자체적으로 primary: true로 처리
        bottom: true, // 하단 제스처 바 보호
        left: true, // 좌측 카메라 노치 보호
        right: true, // 우측 카메라 노치/여백 보호
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Colors.transparent, // 그라디언트가 보이도록 투명 배경
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leadingWidth: headerButtonWidth,
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded),
              iconSize: headerIconSize,
              color: iconColor,
              onPressed: () {
                scaffoldKey.currentState?.openDrawer();
              },
            ),
            automaticallyImplyLeading: false,
            actions: [
              if (onEnterFullScreen != null)
                IconButton(
                  tooltip: '전체 화면',
                  icon: const Icon(Icons.fullscreen_rounded),
                  iconSize: headerIconSize,
                  color: iconColor,
                  onPressed: onEnterFullScreen,
                ),
              SizedBox(
                width: headerButtonWidth,
                child: IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  iconSize: headerIconSize,
                  color: iconColor,
                  onPressed: () {
                    scaffoldKey.currentState?.openEndDrawer();
                  },
                ),
              ),
            ],
          ),
          drawer: LeftSideMenu(isMobileSize: isMobileSize),
          endDrawer: RightSideMenu(isMobileSize: isMobileSize),
          body: Row(
            children: [
              MainNavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
              const VerticalDivider(
                thickness: 1,
                width: 1,
                color: Colors.transparent,
              ), // 투명 구분선
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 0, right: 0, bottom: 0),
                  decoration: BoxDecoration(
                    color: contentBgColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias, // 둥근 모서리에 맞춰 내용 자르기
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
