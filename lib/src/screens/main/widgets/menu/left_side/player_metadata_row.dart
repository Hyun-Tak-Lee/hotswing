import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/models/players/player.dart';

/// 플레이어 메타데이터(게스트, 성별, 그룹, 등급/승률)를 가운뎃점(·)으로 연결하는 텍스트 위젯.
class PlayerMetadataRow extends StatelessWidget {
  const PlayerMetadataRow({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.roleLabel,
    required this.roleColor,
    required this.genderLabel,
    required this.isTablet,
  });

  final Player player;
  final dynamic groupInfo;
  final String roleLabel;
  final Color roleColor;
  final String genderLabel;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final playerColors = context.playerColors;
    final courtColors = context.courtColors;
    final double subTextFontSize = isTablet ? 17.0 : 13.0;

    final List<Widget> items = [];

    if (player.role == 'guest') {
      items.add(
        Text(
          roleLabel,
          style: TextStyle(
            fontSize: subTextFontSize,
            color: roleColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    items.add(
      Text(
        genderLabel,
        style: TextStyle(
          fontSize: subTextFontSize,
          color: courtColors.playerItemGenderText,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (groupInfo != null) {
      items.add(
        Text(
          groupInfo.label,
          style: TextStyle(
            fontSize: subTextFontSize,
            color: groupInfo.color,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    items.add(
      Text(
        player.grade,
        style: TextStyle(
          fontSize: subTextFontSize,
          color: playerColors.rateWidgetSkill,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (isTablet) {
      final double rateFontSize = (subTextFontSize * 0.82).clamp(9.0, 16.0);
      items.add(
        Text(
          player.rate.toString(),
          style: TextStyle(
            fontSize: rateFontSize,
            color: playerColors.rateWidgetValue,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final List<Widget> rowChildren = [];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        final double spacing = (isTablet && i == items.length - 1) ? 3.5 : 8.0;
        rowChildren.add(SizedBox(width: spacing));
      }
      rowChildren.add(items[i]);
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: rowChildren,
      ),
    );
  }
}
