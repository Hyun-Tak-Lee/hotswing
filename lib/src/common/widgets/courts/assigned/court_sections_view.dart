import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/assigned_court_tile.dart';
import 'package:hotswing/src/common/widgets/courts/court_fullscreen_control_bar.dart';
import 'package:hotswing/src/common/widgets/courts/court_layout.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/waiting_players_bottom_sheet.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 배정된 진행 코트들의 목록을 반응형(가로/세로)으로 배치하여 렌더링하는 위젯.
class CourtSectionsView extends StatelessWidget {
  final PlayerDropCallback onPlayerDrop;
  final VoidCallback onCourtPlayerDragStarted;
  final VoidCallback onCourtPlayerDragEnded;
  final bool isClubMatch;
  final bool isFullScreen;
  final VoidCallback? onExitFullScreen;

  const CourtSectionsView({
    super.key,
    required this.onPlayerDrop,
    required this.onCourtPlayerDragStarted,
    required this.onCourtPlayerDragEnded,
    this.isClubMatch = false,
    this.isFullScreen = false,
    this.onExitFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    final playersProvider = context.watch<PlayersProvider>();
    final sectionData = playersProvider.assignedPlayers;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = CourtLayout.resolve(
          constraints: constraints,
          isLandscape: isLandscape,
          isTablet: isTablet,
        );
        final courtTiles = [
          for (int index = 0; index < sectionData.length; index++)
            SizedBox(
              width: layout.courtWidth,
              height: layout.courtHeight,
              child: AssignedCourtTile(
                sectionIndex: index,
                players: sectionData[index],
                courtCount: sectionData.length,
                isFinishing: playersProvider.isCourtFinishing(index),
                isClubMatch: isClubMatch,
                onPlayerDrop: onPlayerDrop,
                onCourtPlayerDragStarted: onCourtPlayerDragStarted,
                onCourtPlayerDragEnded: onCourtPlayerDragEnded,
                onEmptySlotTap: (courtIndex, slotIndex) => _handleEmptySlotTap(
                  context: context,
                  courtIndex: courtIndex,
                  slotIndex: slotIndex,
                ),
              ),
            ),
        ];

        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10.0),
            child: SingleChildScrollView(
              scrollDirection: isLandscape ? Axis.horizontal : Axis.vertical,
              child: isLandscape
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isFullScreen && onExitFullScreen != null)
                          CourtFullscreenControlBar(
                            isLandscape: true,
                            isTablet: isTablet,
                            maxHeight: constraints.maxHeight,
                            onExitFullScreen: onExitFullScreen!,
                          ),
                        ...courtTiles,
                        if (sectionData.isNotEmpty)
                          SizedBox(width: isTablet ? 120.0 : 80.0),
                      ],
                    )
                  : Column(children: courtTiles),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEmptySlotTap({
    required BuildContext context,
    required int courtIndex,
    required int slotIndex,
  }) async {
    final selectedPlayer = await WaitingPlayersBottomSheet.show(
      context: context,
      title: '${courtIndex + 1} 코트 멤버 추가',
    );
    if (selectedPlayer == null || !context.mounted) return;
    context.read<PlayersProvider>().assignUnassignedPlayer(
      player: selectedPlayer,
      targetSectionKind: PlayerSectionKind.assigned.value,
      targetSectionIndex: courtIndex,
      targetSubIndex: slotIndex,
    );
  }
}
