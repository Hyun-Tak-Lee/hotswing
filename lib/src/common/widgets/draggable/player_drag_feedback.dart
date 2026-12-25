import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';

/// 플레이어를 드래그하는 동안 손가락을 따라다니는 카드 위젯.
class PlayerDragFeedback extends StatelessWidget {
  final Player player;
  final GroupInfo? groupInfo;
  final double nameFontSize;
  final double maxWidth;

  const PlayerDragFeedback({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.nameFontSize,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final courtColors = context.courtColors;
    final groupInfo = this.groupInfo;

    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 12.0,
            ),
            decoration: BoxDecoration(
              color: baseColors.cardBg,
              borderRadius: BorderRadius.circular(12.0),
              border: player.role == "manager"
                  ? Border.all(
                      color: playerColors.roleManager.withValues(alpha: 0.75),
                      width: 1.6,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: player.role == "manager"
                      ? playerColors.roleManager.withValues(alpha: 0.12)
                      : baseColors.cardShadow,
                  blurRadius: 15.0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (groupInfo != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6.0),
                    padding: const EdgeInsets.symmetric(
                      vertical: 2.0,
                      horizontal: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: groupInfo.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6.0),
                      border: Border.all(
                        color: groupInfo.color.withValues(alpha: 0.3),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      groupInfo.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (nameFontSize - 7.0).clamp(8.0, 18.0),
                        fontWeight: FontWeight.bold,
                        color: groupInfo.color,
                        height: 1.0,
                        decoration: TextDecoration.none,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        player.name,
                        style: TextStyle(
                          fontSize: nameFontSize,
                          fontWeight: FontWeight.bold,
                          color: courtColors.playerItemTextPrimary,
                          decoration: TextDecoration.none,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        player.gender,
                        style: TextStyle(
                          fontSize: (nameFontSize - 2.0).clamp(10.0, 23.0),
                          fontWeight: FontWeight.bold,
                          color: courtColors.playerItemGenderText,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
