import 'package:flutter/material.dart';
import 'package:hotswing/src/screens/solo_match/solo_match_screen.dart';
import 'package:hotswing/src/screens/group_match/group_match_screen.dart';
import 'package:hotswing/src/screens/players/players_screen.dart';
import 'package:hotswing/src/screens/settings/settings_screen.dart';

/// 선택된 탭 인덱스에 해당하는 화면을 표시하는 위젯.
class MainTabStack extends StatelessWidget {
  const MainTabStack({
    super.key,
    required this.selectedIndex,
    this.isFullScreen = false,
    this.onExitFullScreen,
  });

  final int selectedIndex;
  final bool isFullScreen;
  final VoidCallback? onExitFullScreen;

  @override
  Widget build(BuildContext context) {
    return switch (selectedIndex) {
      0 => SoloMatchScreen(
        isFullScreen: isFullScreen,
        onExitFullScreen: onExitFullScreen,
      ),
      1 => GroupMatchScreen(
        isFullScreen: isFullScreen,
        onExitFullScreen: onExitFullScreen,
      ),
      2 => const PlayersScreen(),
      3 => const SettingsScreen(),
      _ => SoloMatchScreen(
        isFullScreen: isFullScreen,
        onExitFullScreen: onExitFullScreen,
      ),
    };
  }
}
