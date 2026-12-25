import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/match/match_court_section.dart';
import 'package:hotswing/src/common/widgets/match/match_layout.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/player_drag_data.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 경기 방식별 대기 패널을 생성하는 빌더.
typedef WaitingPanelBuilder =
    Widget Function({
      required bool showDeleteOverlay,
      required PlayerDropCallback onPlayerDrop,
    });

/// 개인전과 교류전 화면이 공유하는 코트 배정 및 대기 패널 화면 위젯.
class MatchView extends StatefulWidget {
  /// 교류전 매칭 규칙 사용 여부.
  final bool isClubMatch;

  /// 경기 방식별 대기 패널 빌더.
  final WaitingPanelBuilder waitingPanelBuilder;

  /// 전체화면 모드 활성화 여부.
  final bool isFullScreen;

  /// 전체화면 모드 종료(축소) 콜백.
  final VoidCallback? onExitFullScreen;

  /// [MatchView] 생성자.
  const MatchView({
    super.key,
    required this.isClubMatch,
    required this.waitingPanelBuilder,
    required this.isFullScreen,
    required this.onExitFullScreen,
  });

  @override
  State<MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends State<MatchView> {
  final ValueNotifier<bool> _isDraggingCourtPlayer = ValueNotifier<bool>(false);

  CourtViewSection _selectedView = CourtViewSection.assignedView;

  @override
  void dispose() {
    _isDraggingCourtPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MatchLayout(
      isFullScreen: widget.isFullScreen,
      onExitFullScreen: widget.onExitFullScreen,
      courtSection: MatchCourtSection(
        selectedView: _selectedView,
        onViewChanged: (value) => setState(() => _selectedView = value),
        isClubMatch: widget.isClubMatch,
        isFullScreen: widget.isFullScreen,
        onExitFullScreen: widget.onExitFullScreen,
        onCourtPlayerDragStarted: _onCourtPlayerDragStarted,
        onCourtPlayerDragEnded: _onCourtPlayerDragEnded,
        onPlayerDrop: _handlePlayerDrop,
      ),
      waitingPanel: ValueListenableBuilder<bool>(
        valueListenable: _isDraggingCourtPlayer,
        builder: (context, isDragging, _) => widget.waitingPanelBuilder(
          showDeleteOverlay: isDragging,
          onPlayerDrop: _handlePlayerDrop,
        ),
      ),
    );
  }

  void _handlePlayerDrop(
    BuildContext context,
    PlayerDragData data,
    Player? targetPlayer,
    dynamic targetSectionId,
    String targetSectionKind,
    int targetSectionIndex,
    int targetSubIndex,
  ) {
    HapticFeedback.selectionClick();
    context.read<PlayersProvider>().moveOrSwapPlayer(
      data: data,
      targetSectionKind: targetSectionKind,
      targetSectionIndex: targetSectionIndex,
      targetSubIndex: targetSubIndex,
    );
  }

  void _onCourtPlayerDragStarted() {
    _isDraggingCourtPlayer.value = true;
  }

  void _onCourtPlayerDragEnded() {
    if (!mounted) return;
    _isDraggingCourtPlayer.value = false;
  }
}
