import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';

/// 현재 코트를 다른 코트와 교환하는 팝업 메뉴 버튼.
class CourtSwapMenuButton extends StatelessWidget {
  /// 현재 코트 인덱스.
  final int sectionIndex;

  /// 전체 코트 수.
  final int courtCount;

  /// 교환 대상 코트 선택 시 호출되는 콜백.
  final ValueChanged<int> onSelected;

  /// 메뉴가 표시될 위치 및 오프셋.
  final PopupMenuPosition? position;
  final Offset offset;

  /// 버튼 모양을 그리는 위젯.
  final Widget child;

  const CourtSwapMenuButton({
    super.key,
    required this.sectionIndex,
    required this.courtCount,
    required this.onSelected,
    required this.offset,
    required this.child,
    this.position,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final isTablet = ResponsiveUtils.isTablet(context);

    return PopupMenuButton<int>(
      tooltip: '코트 이동/교환',
      color: baseColors.cardBg,
      elevation: 6,
      position: position,
      offset: offset,
      constraints: const BoxConstraints(minWidth: 80),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => [
        for (int index = 0; index < courtCount; index++)
          if (index != sectionIndex)
            PopupMenuItem<int>(
              value: index,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.swap_horiz_rounded,
                    color: baseColors.primaryAccent,
                    size: isTablet ? 24 : 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${index + 1}번 코트와 교환',
                    style: TextStyle(
                      fontSize: isTablet ? 16.0 : 14.0,
                      color: baseColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
      ],
      child: IgnorePointer(child: child),
    );
  }
}
