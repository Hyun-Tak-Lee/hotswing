import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/main/widgets/menu/left_side/left_side_menu.dart';
import 'package:hotswing/src/screens/main/widgets/menu/right_side/right_side_menu.dart';
import 'package:hotswing/src/screens/main/widgets/navigation/main_navigation_bar.dart';

/// 모바일 세로 모드에서 하단 내비게이션 바를 사용하는 Scaffold 위젯.
class BottomBarScaffold extends StatelessWidget {
  /// 화면 회전으로 레이아웃이 바뀌어도 Scaffold 상태를 유지하기 위한 키.
  final GlobalKey<ScaffoldState> scaffoldKey;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  /// 전체 화면 버튼 콜백. 코트 화면이 아니면 null이며 버튼이 표시되지 않습니다.
  final VoidCallback? onEnterFullScreen;
  final Widget child;

  const BottomBarScaffold({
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

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.transparent, // 그라디언트가 보이도록 투명 배경
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            iconSize: 28.0, // 터치 영역 확보를 위해 약간 크게 설정
            color: iconColor,
            onPressed: () {
              scaffoldKey.currentState?.openDrawer();
            },
          ),
          actions: [
            if (onEnterFullScreen != null)
              IconButton(
                tooltip: '전체 화면',
                icon: const Icon(Icons.fullscreen_rounded),
                iconSize: 28.0,
                color: iconColor,
                onPressed: onEnterFullScreen,
              ),
            IconButton(
              icon: const Icon(Icons.menu_rounded),
              iconSize: 28.0,
              color: iconColor,
              onPressed: () {
                scaffoldKey.currentState?.openEndDrawer();
              },
            ),
          ],
        ),
        drawer: const LeftSideMenu(isMobileSize: true),
        endDrawer: const RightSideMenu(isMobileSize: true),
        body: Container(
          decoration: BoxDecoration(
            color: contentBgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
        bottomNavigationBar: MainNavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
        ),
      ),
    );
  }
}
