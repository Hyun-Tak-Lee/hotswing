import 'package:flutter/material.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 플레이어 메타데이터(게스트, 성별, 그룹)를 가운뎃점(·)으로 연결하는 텍스트 위젯.
class PlayerMetadataText extends StatelessWidget {
  final Player player;
  final dynamic groupInfo;
  final String roleLabel;
  final Color roleColor;
  final String genderLabel;
  final double fontSize;

  const PlayerMetadataText({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.roleLabel,
    required this.roleColor,
    required this.genderLabel,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final List<Widget> items = [];

    if (player.role == 'guest') {
      items.add(
        Text(
          roleLabel,
          style: TextStyle(
            fontSize: fontSize,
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
          fontSize: fontSize,
          color: courtColors.playerItemGenderText,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    if (groupInfo != null) {
      items.add(
        Text(
          '그룹 ${groupInfo.label}',
          style: TextStyle(
            fontSize: fontSize,
            color: groupInfo.color,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: items,
    );
  }
}
