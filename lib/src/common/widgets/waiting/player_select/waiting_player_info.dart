import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';

/// 대기 멤버 카드의 이름, 그룹, 성별, 급수, 경기/대기 횟수를 표시하는 위젯.
class WaitingPlayerInfo extends StatelessWidget {
  final Player player;
  final GroupInfo? groupInfo;

  const WaitingPlayerInfo({
    super.key,
    required this.player,
    required this.groupInfo,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final courtColors = context.courtColors;
    final String genderLabel = player.gender.startsWith('남') ? '남' : '여';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1층: 이름 + 그룹(텍스트) + 게스트(텍스트) - 바닥선(Baseline) 기준 정렬
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                player.name,
                style: TextStyle(
                  fontSize: 20.5,
                  fontWeight: FontWeight.bold,
                  color: baseColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (groupInfo != null && groupInfo!.label.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                groupInfo!.label,
                style: TextStyle(
                  fontSize: 14.5,
                  color: groupInfo!.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (player.role == 'guest') ...[
              const SizedBox(width: 8),
              Text(
                '게스트',
                style: TextStyle(
                  fontSize: 13.5,
                  color: playerColors.roleGuest,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        // 2층: 성별, 급수, 경기(+lated), 대기
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                genderLabel,
                style: TextStyle(
                  fontSize: 15.5,
                  color: courtColors.playerItemGenderText,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                player.grade,
                style: TextStyle(
                  fontSize: 15.5,
                  color: playerColors.rateWidgetSkill,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${player.played}${player.lated != 0 ? ' (+${player.lated})' : ''}경기',
                style: TextStyle(
                  fontSize: 15.0,
                  color: baseColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${player.waited}대기',
                style: TextStyle(
                  fontSize: 15.0,
                  color: baseColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
