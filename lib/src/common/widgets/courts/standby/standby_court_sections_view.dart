import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/court_fullscreen_control_bar.dart';
import 'package:hotswing/src/common/widgets/courts/court_layout.dart';
import 'package:hotswing/src/common/widgets/courts/standby/add_standby_court_button.dart';
import 'package:hotswing/src/common/widgets/courts/standby/animated_court_entry.dart';
import 'package:hotswing/src/common/widgets/courts/standby/standby_court_tile.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 대기 코트들의 목록과 코트 추가 영역을 반응형으로 렌더링하는 위젯.
class StandbyCourtSectionsView extends StatelessWidget {
  final PlayerDropCallback onPlayerDrop;
  final VoidCallback onCourtPlayerDragStarted;
  final VoidCallback onCourtPlayerDragEnded;
  final bool isClubMatch;
  final bool isFullScreen;
  final VoidCallback? onExitFullScreen;

  const StandbyCourtSectionsView({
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
    final sectionData = playersProvider.standbyPlayers;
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
          for (final (index, players) in sectionData.indexed)
            AnimatedCourtEntry(
              key: ObjectKey(players),
              axis: isLandscape ? Axis.horizontal : Axis.vertical,
              onRemove: () => playersProvider.removeStandByPlayers(players),
              builder: (context, startRemove) => SizedBox(
                width: layout.courtWidth,
                height: layout.courtHeight,
                child: StandbyCourtTile(
                  sectionIndex: index,
                  players: players,
                  courtCount: sectionData.length,
                  isClubMatch: isClubMatch,
                  onPlayerDrop: onPlayerDrop,
                  onCourtPlayerDragStarted: onCourtPlayerDragStarted,
                  onCourtPlayerDragEnded: onCourtPlayerDragEnded,
                  onRemoveCourt: startRemove,
                ),
              ),
            ),
        ];
        final addCourtButton = AddStandbyCourtButton(
          isLandscape: isLandscape,
          onTap: playersProvider.addStandByPlayers,
        );

        return Align(
          alignment: isLandscape ? Alignment.centerLeft : Alignment.topCenter,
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
                        addCourtButton,
                        if (sectionData.isNotEmpty)
                          SizedBox(width: isTablet ? 200.0 : 100.0),
                      ],
                    )
                  : Column(
                      children: [
                        ...courtTiles,
                        addCourtButton,
                        if (sectionData.isNotEmpty)
                          SizedBox(height: isTablet ? 600.0 : 300.0),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
