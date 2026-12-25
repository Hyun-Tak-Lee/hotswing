import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 코트에 배정된 플레이어 카드 우측 상단의 배정 해제(X) 버튼.
class PlayerRemoveButton extends StatelessWidget {
  final double touchSize;
  final double iconSize;
  final VoidCallback? onTap;

  const PlayerRemoveButton({
    super.key,
    required this.touchSize,
    required this.iconSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // 콜백이 없어도 탭이 아래 카드로 전달되지 않도록 항상 처리합니다.
      onTap: () => onTap?.call(),
      child: Container(
        width: touchSize,
        height: touchSize,
        alignment: Alignment.center,
        child: Icon(
          Icons.close,
          size: iconSize,
          color: context.courtColors.dropZoneCloseIcon,
        ),
      ),
    );
  }
}
