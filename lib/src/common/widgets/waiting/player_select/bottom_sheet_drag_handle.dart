import 'package:flutter/material.dart';

/// 바텀시트 상단의 드래그 손잡이 위젯.
class BottomSheetDragHandle extends StatelessWidget {
  const BottomSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.0,
      height: 4.0,
      margin: const EdgeInsets.only(top: 10.0, bottom: 6.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(80),
        borderRadius: BorderRadius.circular(2.0),
      ),
    );
  }
}
