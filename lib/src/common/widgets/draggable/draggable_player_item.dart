import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/dialogs/game_played/game_played_dialog.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drag_feedback.dart';
import 'package:hotswing/src/common/widgets/draggable/player_item_card.dart';
import 'package:hotswing/src/common/widgets/draggable/player_item_metrics.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';
import 'package:hotswing/src/models/ui/player_drag_data.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';
import 'package:realm/realm.dart';

/// 개별 플레이어의 상세 정보(이름, 등급, 통계, 그룹)를 표시하며 드래그 조작을 지원하는 위젯.
class DraggablePlayerItem extends StatelessWidget {
  final Player player;
  final dynamic sourceSectionId;
  final String sectionKind;
  final int sectionIndex;
  final int subIndex;
  final bool isDragEnabled;
  final bool showRemoveButton;
  final VoidCallback? onDragStarted;
  final VoidCallback? onDragEnded;
  final VoidCallback? onPlayerRemoved;

  const DraggablePlayerItem({
    super.key,
    required this.player,
    required this.sourceSectionId,
    required this.sectionKind,
    required this.sectionIndex,
    required this.subIndex,
    this.isDragEnabled = true,
    this.showRemoveButton = false,
    this.onDragStarted,
    this.onDragEnded,
    this.onPlayerRemoved,
  });

  @override
  Widget build(BuildContext context) {
    // 해당 플레이어의 그룹 정보가 변경될 때만 리빌드되도록 선별 구독
    final groupInfo = context.select<PlayersProvider, GroupInfo?>(
      (p) => p.getGroupInfo(player.id),
    );
    final isTablet = ResponsiveUtils.isTablet(context);
    final bool isCourtPanel =
        sectionKind == 'assigned' || sectionKind == 'standby';

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = PlayerItemMetrics.resolve(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            isCourtPanel: isCourtPanel,
            isTablet: isTablet,
          );

          final playerItemCard = PlayerItemCard(
            player: player,
            groupInfo: groupInfo,
            metrics: metrics,
            isCourtPanel: isCourtPanel,
            showRemoveButton: showRemoveButton,
            onPlayerRemoved: onPlayerRemoved,
          );

          // 탭 기능을 추가하기 위해 GestureDetector로 감싼 위젯
          final interactivePlayerCard = GestureDetector(
            onTap: () => _showGamePlayedDialog(context),
            child: playerItemCard,
          );

          if (!isDragEnabled) {
            return interactivePlayerCard;
          }

          return LongPressDraggable<PlayerDragData>(
            data: PlayerDragData(
              player: player,
              sourceSectionId: sourceSectionId,
              sectionKind: sectionKind,
              sectionIndex: sectionIndex,
              subIndex: subIndex,
            ),
            feedback: PlayerDragFeedback(
              player: player,
              groupInfo: groupInfo,
              nameFontSize: metrics.nameFontSize,
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            // 드래그 중에는 순수 UI만 표시 (탭 기능 없음)
            childWhenDragging: Opacity(opacity: 0.5, child: playerItemCard),
            onDragStarted: () {
              HapticFeedback.lightImpact();
              if (sectionIndex != -1 && onDragStarted != null) {
                onDragStarted!();
              }
            },
            onDraggableCanceled: (velocity, offset) {
              if (sectionIndex != -1 && onDragEnded != null) {
                onDragEnded!();
              }
            },
            onDragCompleted: () {
              if (sectionIndex != -1 && onDragEnded != null) {
                onDragEnded!();
              }
            },
            // 실제 드래그 대상이 되는 자식 위젯 (탭 기능 포함)
            child: interactivePlayerCard,
          );
        },
      ),
    );
  }

  void _showGamePlayedDialog(BuildContext context) {
    final playersProvider = context.read<PlayersProvider>();
    final Map<String, int> newGamesPlayedWithMap = player.gamesPlayedWith.map((
      key,
      value,
    ) {
      final newKey =
          playersProvider.getPlayerById(ObjectId.fromHexString(key))?.name ??
          "";
      return MapEntry(newKey, value);
    });

    final List<String> allPlayerNames = playersProvider.players.values
        .map((p) => p.name)
        .toList();
    final Set<String> playedWithPlayerNames = newGamesPlayedWithMap.keys
        .toSet();
    final List<String> notPlayedWithNames = allPlayerNames
        .where(
          (name) =>
              !playedWithPlayerNames.contains(name) && name != player.name,
        )
        .toList();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return GamePlayedDialog(
          gamesPlayedWithMap: newGamesPlayedWithMap,
          player: player,
          notPlayedWithNames: notPlayedWithNames,
        );
      },
    );
  }
}
