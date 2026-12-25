import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/court_card.dart';
import 'package:hotswing/src/common/widgets/courts/court_swap_menu_button.dart';
import 'package:hotswing/src/common/widgets/courts/standby/standby_gradient_button.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/waiting_players_bottom_sheet.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 대기 코트 한 개의 카드와 헤더 액션(비우기, 자동 매칭, 삭제, 교환)을 구성하는 위젯.
class StandbyCourtTile extends StatelessWidget {
  final int sectionIndex;
  final List<Player?> players;
  final int courtCount;
  final bool isClubMatch;
  final PlayerDropCallback onPlayerDrop;
  final VoidCallback onCourtPlayerDragStarted;
  final VoidCallback onCourtPlayerDragEnded;

  /// 코트 삭제 버튼을 눌렀을 때 호출되는 콜백.
  final VoidCallback onRemoveCourt;

  const StandbyCourtTile({
    super.key,
    required this.sectionIndex,
    required this.players,
    required this.courtCount,
    required this.isClubMatch,
    required this.onPlayerDrop,
    required this.onCourtPlayerDragStarted,
    required this.onCourtPlayerDragEnded,
    required this.onRemoveCourt,
  });

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final isTablet = ResponsiveUtils.isTablet(context);
    final playersProvider = context.read<PlayersProvider>();

    final double buttonWidth = isTablet ? 50.0 : 40.0;
    final double buttonHeight = isTablet ? 45.0 : 30.0;
    final double iconSize = isTablet ? 24.0 : 18.0;

    return CourtCard(
      sectionIndex: sectionIndex,
      players: players,
      sectionKind: PlayerSectionKind.standby.value,
      onPlayerDrop: onPlayerDrop,
      onCourtPlayerDragStarted: onCourtPlayerDragStarted,
      onCourtPlayerDragEnded: onCourtPlayerDragEnded,
      onPlayerRemoved: (courtIndex, playerIndex) {
        final removed = playersProvider.removeStandbyPlayer(
          courtIndex,
          playerIndex,
        );
        if (removed != null) {
          playersProvider.addUnassignedPlayer(removed);
        }
      },
      onEmptySlotTap: (courtIndex, slotIndex) => _handleEmptySlotTap(
        context: context,
        courtIndex: courtIndex,
        slotIndex: slotIndex,
      ),
      headerActions: [
        // 새로고침 버튼
        StandbyGradientButton(
          width: buttonWidth,
          height: buttonHeight,
          colors: [courtColors.btnRemoveStart, courtColors.btnRemoveEnd],
          onTap: () => playersProvider.movePlayersFromCourtToUnassigned(
            sectionIndex: sectionIndex,
            targetCourtKind: PlayerSectionKind.standby.value,
            played: 0,
          ),
          child: Icon(Icons.group_remove, size: iconSize, color: Colors.white),
        ),
        // 자동 매칭 버튼
        StandbyGradientButton(
          width: isTablet ? 120.0 : 80.0,
          height: buttonHeight,
          colors: [courtColors.btnAutoMatchStart, courtColors.btnAutoMatchEnd],
          onTap: () => playersProvider.assignNextPlayersToStandbyCourt(
            sectionIndex,
            isClubMatch: isClubMatch,
          ),
          child: Text(
            '자동 매칭',
            style: TextStyle(
              fontSize: isTablet ? 20.0 : 12.0,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // 코트 삭제 버튼
        StandbyGradientButton(
          width: buttonWidth,
          height: buttonHeight,
          colors: [
            courtColors.btnRemoveCourtStart,
            courtColors.btnRemoveCourtEnd,
          ],
          onTap: onRemoveCourt,
          child: Icon(Icons.remove, size: iconSize, color: Colors.white),
        ),
        CourtSwapMenuButton(
          sectionIndex: sectionIndex,
          courtCount: courtCount,
          offset: const Offset(0, 40),
          onSelected: (targetIndex) =>
              playersProvider.swapStandbyCourts(sectionIndex, targetIndex),
          child: StandbyGradientButton(
            width: buttonWidth,
            height: buttonHeight,
            colors: [courtColors.btnSwapStart, courtColors.btnSwapEnd],
            onTap: () {},
            child: Icon(Icons.swap_horiz, size: iconSize, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _handleEmptySlotTap({
    required BuildContext context,
    required int courtIndex,
    required int slotIndex,
  }) async {
    final selectedPlayer = await WaitingPlayersBottomSheet.show(
      context: context,
      title: '대기 ${courtIndex + 1} 코트 멤버 추가',
    );
    if (selectedPlayer == null || !context.mounted) return;
    context.read<PlayersProvider>().assignUnassignedPlayer(
      player: selectedPlayer,
      targetSectionKind: PlayerSectionKind.standby.value,
      targetSectionIndex: courtIndex,
      targetSubIndex: slotIndex,
    );
  }
}
