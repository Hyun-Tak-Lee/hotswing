import 'package:flutter/material.dart';
import 'package:hotswing/src/common/widgets/match/match_view.dart';
import 'package:hotswing/src/screens/solo_match/widgets/waiting_players_panel.dart';

/// 개인전 매칭 및 코트 배정, 대기열 패널을 표시하는 메인 화면 위젯.
class SoloMatchScreen extends StatelessWidget {
  /// 전체화면 모드 활성화 여부.
  final bool isFullScreen;

  /// 전체화면 모드 종료(축소) 콜백.
  final VoidCallback? onExitFullScreen;

  /// [SoloMatchScreen] 생성자.
  const SoloMatchScreen({
    super.key,
    this.isFullScreen = false,
    this.onExitFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    return MatchView(
      isClubMatch: false,
      isFullScreen: isFullScreen,
      onExitFullScreen: onExitFullScreen,
      waitingPanelBuilder: WaitingPlayersPanel.new,
    );
  }
}
