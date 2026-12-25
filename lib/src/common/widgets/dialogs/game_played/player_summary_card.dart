import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/dialogs/game_played/play_summary_divider.dart';
import 'package:hotswing/src/common/widgets/dialogs/game_played/play_summary_item.dart';
import 'package:hotswing/src/models/players/player.dart';

/// 선수의 경기 횟수, 대기 횟수, 총 경기 시간을 요약하는 카드 위젯.
class PlayerSummaryCard extends StatelessWidget {
  final Player player;

  const PlayerSummaryCard({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final formColors = context.formColors;
    final dialogColors = context.dialogColors;
    final isTablet = ResponsiveUtils.isTablet(context);

    // 상세 시간 포맷팅 (1시간 이상 시 시간 단위 추가)
    final int totalPlaySeconds = player.playTime;
    final String formattedPlayTime;
    if (totalPlaySeconds >= 3600) {
      final int hours = totalPlaySeconds ~/ 3600;
      final int minutes = (totalPlaySeconds % 3600) ~/ 60;
      final int seconds = totalPlaySeconds % 60;
      formattedPlayTime = '$hours시간 $minutes분 $seconds초';
    } else {
      formattedPlayTime =
          '${totalPlaySeconds ~/ 60}분 ${totalPlaySeconds % 60}초';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 10.0 : 12.0,
        horizontal: isTablet ? 12.0 : 16.0,
      ),
      decoration: BoxDecoration(
        color: dialogColors.dialogSummaryBg,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: dialogColors.dialogSummaryBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: PlaySummaryItem(
              label: '경기 횟수',
              value:
                  '${player.played}${player.lated != 0 ? ' (+${player.lated})' : ''}회',
              labelColor: baseColors.textSecondary,
              valueColor: baseColors.primaryAccent,
            ),
          ),
          PlaySummaryDivider(color: formColors.filterDivider),
          Expanded(
            child: PlaySummaryItem(
              label: '대기 횟수',
              value: '${player.waited}회',
              labelColor: baseColors.textSecondary,
              valueColor: baseColors.textSecondary,
            ),
          ),
          PlaySummaryDivider(color: formColors.filterDivider),
          Expanded(
            child: PlaySummaryItem(
              label: '경기 시간',
              value: formattedPlayTime,
              labelColor: baseColors.textSecondary,
              valueColor: playerColors.genderTag,
            ),
          ),
        ],
      ),
    );
  }
}
