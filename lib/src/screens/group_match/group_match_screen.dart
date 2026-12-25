import 'package:flutter/material.dart';
import 'package:hotswing/src/common/widgets/match/match_view.dart';
import 'package:hotswing/src/screens/group_match/widgets/group_waiting/group_waiting_players_panel.dart';

/// 클럽/교류전 매칭 및 코트 배정, 그룹 대기열 패널을 표시하는 화면 위젯.
class GroupMatchScreen extends StatelessWidget {
  /// 전체화면 모드 활성화 여부.
  final bool isFullScreen;

  /// 전체화면 모드 종료(축소) 콜백.
  final VoidCallback? onExitFullScreen;

  /// [GroupMatchScreen] 생성자.
  const GroupMatchScreen({
    super.key,
    this.isFullScreen = false,
    this.onExitFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    return MatchView(
      isClubMatch: true,
      isFullScreen: isFullScreen,
      onExitFullScreen: onExitFullScreen,
      waitingPanelBuilder: GroupWaitingPlayersPanel.new,
    );
  }
}
