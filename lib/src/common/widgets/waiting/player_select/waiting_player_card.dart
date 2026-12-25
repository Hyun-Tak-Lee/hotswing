import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/waiting_player_info.dart';

/// 참여자 목록 및 멤버 목록 카드 스타일을 적용한 대기 멤버 항목 카드 위젯.
/// 비활성 유저는 대기 패널과 동일하게 비활성 배경 및 투명도(0.4)가 적용됩니다.
class WaitingPlayerCard extends StatelessWidget {
  final Player player;
  final GroupInfo? groupInfo;
  final VoidCallback onTap;

  const WaitingPlayerCard({
    super.key,
    required this.player,
    required this.groupInfo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final playerColors = context.playerColors;
    final courtColors = context.courtColors;
    final isManager = player.role == 'manager';
    final isActive = player.activate;

    final BoxDecoration decoration = isActive
        ? BoxDecoration(
            gradient: LinearGradient(
              colors: [
                playerColors.playerItemActiveStart,
                playerColors.playerItemActiveEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isManager
                  ? playerColors.roleManager.withValues(alpha: 0.75)
                  : Colors.transparent,
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: isManager
                    ? playerColors.roleManager.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          )
        : BoxDecoration(
            color: courtColors.dropZoneInactiveBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.transparent, width: 1.6),
          );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Opacity(
            opacity: isActive ? 1.0 : 0.4,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 10.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: WaitingPlayerInfo(
                      player: player,
                      groupInfo: groupInfo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 우측 추가 버튼
                  Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 20.0,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
