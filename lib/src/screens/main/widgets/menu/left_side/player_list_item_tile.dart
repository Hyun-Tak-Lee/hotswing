import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/widgets/player/player_name_and_description.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/screens/main/widgets/menu/left_side/player_metadata_row.dart';

/// 참여자 목록의 단일 항목 카드 위젯.
class PlayerListItemTile extends StatelessWidget {
  const PlayerListItemTile({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.isMobile,
    required this.isTablet,
    required this.roleLabel,
    required this.roleColor,
    required this.genderLabel,
    required this.onToggleActivate,
    required this.onEdit,
    required this.onDelete,
  });

  final Player player;
  final dynamic groupInfo;
  final bool isMobile;
  final bool isTablet;
  final String roleLabel;
  final Color roleColor;
  final String genderLabel;
  final VoidCallback onToggleActivate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final double nameFontSize = isTablet ? 21.0 : 17.5;
    final double iconSize = isTablet ? 28.0 : 21.0;
    final EdgeInsets buttonPadding = EdgeInsets.all(isTablet ? 10.0 : 7.0);
    final double minTouchTargetSize = isTablet ? 48.0 : 36.0;
    final double iconSpacing = isTablet ? 8.0 : 2.0;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 12.0 : 16.0,
        vertical: 4.0,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: player.activate == false
              ? [
                  playerColors.playerItemInactive,
                  playerColors.playerItemInactive,
                ]
              : [
                  playerColors.playerItemActiveStart,
                  playerColors.playerItemActiveEnd,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: player.role == 'manager'
              ? playerColors.roleManager.withValues(alpha: 0.75)
              : Colors.transparent,
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: player.role == 'manager'
                ? playerColors.roleManager.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12.0 : 16.0,
          vertical: isMobile ? 10.0 : 12.0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlayerNameAndDescription(
                    name: player.name,
                    description: player.description,
                    nameFontSize: nameFontSize,
                    descFontSize: nameFontSize * 0.8,
                    nameColor: baseColors.textPrimary,
                    descColor: baseColors.textSecondary,
                  ),
                  const SizedBox(height: 5),
                  PlayerMetadataRow(
                    player: player,
                    groupInfo: groupInfo,
                    roleLabel: roleLabel,
                    roleColor: roleColor,
                    genderLabel: genderLabel,
                    isTablet: isTablet,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: player.activate ? '비활성화' : '활성화',
                  icon: Icon(
                    player.activate ? Icons.block : Icons.check_circle_outline,
                  ),
                  iconSize: iconSize,
                  padding: buttonPadding,
                  constraints: BoxConstraints(
                    minWidth: minTouchTargetSize,
                    minHeight: minTouchTargetSize,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: onToggleActivate,
                ),
                SizedBox(width: iconSpacing),
                IconButton(
                  tooltip: '수정',
                  icon: const Icon(Icons.edit_outlined),
                  iconSize: iconSize,
                  padding: buttonPadding,
                  constraints: BoxConstraints(
                    minWidth: minTouchTargetSize,
                    minHeight: minTouchTargetSize,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                ),
                SizedBox(width: iconSpacing),
                IconButton(
                  tooltip: '제외',
                  icon: const Icon(Icons.delete_outline),
                  iconSize: iconSize,
                  padding: buttonPadding,
                  constraints: BoxConstraints(
                    minWidth: minTouchTargetSize,
                    minHeight: minTouchTargetSize,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
