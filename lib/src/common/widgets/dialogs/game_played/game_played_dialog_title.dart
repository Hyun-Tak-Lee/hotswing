import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:provider/provider.dart';

/// 선수 상세 다이얼로그의 이름, 성별, 급수, 그룹을 표시하는 타이틀 위젯.
class GamePlayedDialogTitle extends StatelessWidget {
  final Player player;

  const GamePlayedDialogTitle({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final courtColors = context.courtColors;
    final groupInfo = context.watch<PlayersProvider>().getGroupInfo(player.id);
    final isTablet = ResponsiveUtils.isTablet(context);
    final double titleFontSize = isTablet ? 21.0 : 17.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            player.name,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: baseColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          '${player.gender}  ${player.grade} (${player.rate})',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: courtColors.playerItemGenderText,
          ),
        ),
        if (groupInfo != null) ...[
          const SizedBox(width: 8.0),
          Text(
            groupInfo.label,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: groupInfo.color,
            ),
          ),
        ],
      ],
    );
  }
}
