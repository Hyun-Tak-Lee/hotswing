import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/draggable/detailed_player_content.dart';
import 'package:hotswing/src/common/widgets/draggable/player_item_metrics.dart';
import 'package:hotswing/src/common/widgets/draggable/player_remove_button.dart';
import 'package:hotswing/src/common/widgets/draggable/simplified_player_content.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';

/// 조작 기능 없이 플레이어 정보와 배정 해제 버튼만 표시하는 카드 위젯.
class PlayerItemCard extends StatelessWidget {
  final Player player;
  final GroupInfo? groupInfo;
  final PlayerItemMetrics metrics;

  /// 코트 내부 카드 여부. 코트에서는 간략 정보, 대기 패널에서는 상세 정보를 표시합니다.
  final bool isCourtPanel;
  final bool showRemoveButton;
  final VoidCallback? onPlayerRemoved;

  const PlayerItemCard({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.metrics,
    required this.isCourtPanel,
    required this.showRemoveButton,
    required this.onPlayerRemoved,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    // X 삭제 버튼 터치 타겟(36~42px) 및 시각적 아이콘 크기(16.5~20px) 넉넉하게 확보
    final double removeBtnTouchSize = isTablet ? 42.0 : 36.0;

    return Stack(
      children: [
        Container(
          height: metrics.availHeight, // 부모 드롭존의 높이를 가득 채우도록 함
          padding: EdgeInsets.symmetric(
            vertical: metrics.verticalPadding,
            horizontal: 2.0,
          ),
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: isCourtPanel
              ? SimplifiedPlayerContent(
                  player: player,
                  groupInfo: groupInfo,
                  nameFontSize: metrics.nameFontSize,
                  skillFontSize: metrics.skillFontSize,
                  spacing: metrics.spacing,
                  availHeight: metrics.availHeight,
                  hasRemoveButton: showRemoveButton,
                  removeBtnSize: removeBtnTouchSize,
                  isTablet: isTablet,
                )
              : DetailedPlayerContent(
                  player: player,
                  groupInfo: groupInfo,
                  nameFontSize: metrics.nameFontSize,
                  skillFontSize: metrics.skillFontSize,
                  detailFontSize: metrics.detailFontSize,
                  spacing: metrics.spacing,
                  availHeight: metrics.availHeight,
                  timeDisplay: _formatPlayTime(player.playTime),
                  hasRemoveButton: showRemoveButton,
                  removeBtnSize: removeBtnTouchSize,
                  isTablet: isTablet,
                ),
        ),
        if (showRemoveButton)
          Positioned(
            top: 0.0,
            right: 0.0,
            child: PlayerRemoveButton(
              touchSize: removeBtnTouchSize,
              iconSize: isTablet ? 20.0 : 16.5,
              onTap: onPlayerRemoved,
            ),
          ),
      ],
    );
  }

  /// 시간 표시 포맷팅 (60분 이상: Xh Ym, 60분 미만: MM:SS)
  String _formatPlayTime(int totalSeconds) {
    if (totalSeconds >= 3600) {
      final int hours = totalSeconds ~/ 3600;
      final int minutes = (totalSeconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
    final String minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final String seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
