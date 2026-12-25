import 'package:flutter/material.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_zone.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/models/players/player.dart';

/// 대기 플레이어를 드래그 가능한 카드 목록으로 표시하는 위젯.
class WaitingPlayerList extends StatelessWidget {
  final List<Player> players;

  /// 드롭 영역 식별자의 접두어. 목록 인덱스가 뒤에 붙습니다.
  final String sectionIdPrefix;

  /// 가로 목록 여부.
  final bool isLandscape;

  /// 가로 목록일 때 카드 한 장의 너비.
  final double landscapeCardWidth;

  final PlayerDropCallback onPlayerDrop;

  const WaitingPlayerList({
    super.key,
    required this.players,
    required this.sectionIdPrefix,
    required this.isLandscape,
    required this.landscapeCardWidth,
    required this.onPlayerDrop,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: isLandscape ? Axis.horizontal : Axis.vertical,
      itemCount: players.length,
      itemBuilder: (context, playerIndex) {
        final dropZone = PlayerDropZone(
          player: players[playerIndex],
          sectionId: '$sectionIdPrefix$playerIndex',
          sectionKind: PlayerSectionKind.unassigned.value,
          sectionIndex: -1,
          subIndex: playerIndex,
          onPlayerDropped:
              (
                data,
                droppedOnPlayer,
                targetId,
                sectionKind,
                targetSectionIdx,
                targetSubIdx,
              ) => onPlayerDrop(
                context,
                data,
                droppedOnPlayer,
                targetId,
                sectionKind,
                targetSectionIdx,
                targetSubIdx,
              ),
        );
        return isLandscape
            ? SizedBox(width: landscapeCardWidth, child: dropZone)
            : dropZone;
      },
    );
  }
}
