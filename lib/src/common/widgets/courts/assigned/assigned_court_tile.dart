import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/court_constants.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/assigned_gradient_button.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/auto_match_split_button.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/court_finish_timer_button.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/court_speak_button.dart';
import 'package:hotswing/src/common/widgets/courts/court_card.dart';
import 'package:hotswing/src/common/widgets/courts/court_swap_menu_button.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 진행 코트 한 개의 카드와 헤더 액션(비우기, 자동 매칭/종료, 교환, 호명)을 구성하는 위젯.
class AssignedCourtTile extends StatelessWidget {
  final int sectionIndex;
  final List<Player?> players;
  final int courtCount;
  final bool isFinishing;
  final bool isClubMatch;
  final PlayerDropCallback onPlayerDrop;
  final VoidCallback onCourtPlayerDragStarted;
  final VoidCallback onCourtPlayerDragEnded;
  final void Function(int courtIndex, int slotIndex) onEmptySlotTap;

  const AssignedCourtTile({
    super.key,
    required this.sectionIndex,
    required this.players,
    required this.courtCount,
    required this.isFinishing,
    required this.isClubMatch,
    required this.onPlayerDrop,
    required this.onCourtPlayerDragStarted,
    required this.onCourtPlayerDragEnded,
    required this.onEmptySlotTap,
  });

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final isTablet = ResponsiveUtils.isTablet(context);
    final playersProvider = context.read<PlayersProvider>();
    final bool isGameStarted =
        players.whereType<Player>().length == CourtConstants.capacity;

    final double buttonWidth = isTablet ? 50.0 : 40.0;
    final double buttonHeight = isTablet ? 45.0 : 30.0;
    final double iconSize = isTablet ? 24.0 : 18.0;

    return CourtCard(
      sectionIndex: sectionIndex,
      players: players,
      sectionKind: PlayerSectionKind.assigned.value,
      onPlayerDrop: onPlayerDrop,
      onCourtPlayerDragStarted: onCourtPlayerDragStarted,
      onCourtPlayerDragEnded: onCourtPlayerDragEnded,
      onPlayerRemoved: (courtIndex, playerIndex) {
        final removed = playersProvider.removeAssignedPlayer(
          courtIndex,
          playerIndex,
        );
        if (removed != null) {
          playersProvider.addUnassignedPlayer(removed);
        }
      },
      onEmptySlotTap: onEmptySlotTap,
      headerActions: [
        // 새로고침 버튼
        AssignedGradientButton(
          width: buttonWidth,
          height: buttonHeight,
          colors: [courtColors.btnRemoveStart, courtColors.btnRemoveEnd],
          onTap: () => playersProvider.movePlayersFromCourtToUnassigned(
            sectionIndex: sectionIndex,
            targetCourtKind: PlayerSectionKind.assigned.value,
            played: 0,
          ),
          child: Icon(Icons.group_remove, size: iconSize, color: Colors.white),
        ),
        // 자동 매칭 / 경기 종료 버튼
        if (!isGameStarted)
          AutoMatchSplitButton(
            isTablet: isTablet,
            item: players,
            sectionIndex: sectionIndex,
            isClubMatch: isClubMatch,
          )
        else
          CourtFinishTimerButton(
            sectionIndex: sectionIndex,
            isTablet: isTablet,
            isLoading: isFinishing,
            onTap: () =>
                playersProvider.finishCourtMatch(sectionIndex: sectionIndex),
          ),
        CourtSwapMenuButton(
          sectionIndex: sectionIndex,
          courtCount: courtCount,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          onSelected: (targetIndex) =>
              playersProvider.swapAssignedCourts(sectionIndex, targetIndex),
          child: AssignedGradientButton(
            width: buttonWidth,
            height: buttonHeight,
            colors: [courtColors.btnSwapStart, courtColors.btnSwapEnd],
            onTap: () {},
            child: Icon(Icons.swap_horiz, size: iconSize, color: Colors.white),
          ),
        ),
        // 사운드(선수 호명) 버튼: 4명이 채워졌을 때만 노출
        if (isGameStarted)
          CourtSpeakButton(sectionIndex: sectionIndex, players: players),
      ],
    );
  }
}
