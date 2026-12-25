import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/dialogs/manager_auth/manager_auth_overlay.dart';
import 'package:hotswing/src/screens/main/widgets/match_type_conflict_dialog.dart';
import 'package:hotswing/src/screens/main/widgets/scaffold/bottom_bar_scaffold.dart';
import 'package:hotswing/src/screens/main/widgets/scaffold/rail_scaffold.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/main/widgets/scaffold/full_screen_scaffold.dart';
import 'package:hotswing/src/screens/main/widgets/scaffold/main_tab_stack.dart';

/// 모바일/태블릿 반응형 네비게이션 및 주요 화면 전환을 관괄하는 메인 래퍼 위젯.
class MainWrapper extends StatefulWidget {
  /// [MainWrapper] 생성자.
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _isFullScreen = false;

  /// 전체화면 전환 시 화면 트리 위치가 바뀌어도 탭 화면의 State(선택된 뷰 등)를 보존하기 위한 키.
  final GlobalKey _tabStackKey = GlobalKey();

  @override
  void dispose() {
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final useNavigationRail = isTablet || isLandscape;
    final bool isCourtScreen = _selectedIndex == 0 || _selectedIndex == 1;

    if (_isFullScreen && isCourtScreen) {
      return FullScreenScaffold(
        backgroundColor: context.baseColors.contentBg,
        onExitFullScreen: () => _setFullScreen(false),
        child: MainTabStack(
          key: _tabStackKey,
          selectedIndex: _selectedIndex,
          isFullScreen: true,
          onExitFullScreen: () => _setFullScreen(false),
        ),
      );
    }

    final tabStack = MainTabStack(
      key: _tabStackKey,
      selectedIndex: _selectedIndex,
    );
    final onEnterFullScreen = isCourtScreen ? () => _setFullScreen(true) : null;

    if (useNavigationRail) {
      return RailScaffold(
        scaffoldKey: _scaffoldKey,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        onEnterFullScreen: onEnterFullScreen,
        child: tabStack,
      );
    }

    return BottomBarScaffold(
      scaffoldKey: _scaffoldKey,
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onDestinationSelected,
      onEnterFullScreen: onEnterFullScreen,
      child: tabStack,
    );
  }

  void _onDestinationSelected(int index) async {
    if (_selectedIndex == index) return;

    final playersProvider = context.read<PlayersProvider>();
    // 개인전(0) <-> 교류전(1) 상호 전환 시 코트에 선수가 1명이라도 배정되어 있다면 전환을 차단합니다.
    if ((_selectedIndex == 0 && index == 1) ||
        (_selectedIndex == 1 && index == 0)) {
      if (playersProvider.hasActivePlayers) {
        _showMatchTypeConflictDialog(context);
        return;
      }
    }

    if (index == 2) {
      // 플레이어 화면(index=2) 진입 시 인증 오버레이 띄우기
      if (!mounted) return;
      final bool? isAuthenticated = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (context) => const ManagerAuthOverlay(),
      );

      // 인증 취소 또는 실패 시 화면 전환 중지
      if (isAuthenticated != true) {
        return;
      }
    }

    if (index != 0 && index != 1) {
      _setFullScreen(false);
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  void _showMatchTypeConflictDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const MatchTypeConflictDialog(),
    );
  }

  void _setFullScreen(bool value) {
    if (_isFullScreen == value) return;
    setState(() {
      _isFullScreen = value;
    });
    if (value) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      // 앱 기본 상태(상태바/네비게이션바 표시)로 복원합니다.
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
  }
}
