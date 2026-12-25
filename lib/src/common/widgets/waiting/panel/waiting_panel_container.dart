import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 대기 플레이어 목록을 감싸는 그라데이션 배경 컨테이너 위젯.
class WaitingPanelContainer extends StatelessWidget {
  final Widget child;

  const WaitingPanelContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            courtColors.waitingPanelBgStart,
            courtColors.waitingPanelBgEnd,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: child,
    );
  }
}
