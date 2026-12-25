import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/draggable/player_drop_callback.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/models/ui/player_drag_data.dart';

/// 코트의 플레이어를 드래그하는 동안 대기 패널 위에 표시되는 배정 해제 드롭 영역 위젯.
class WaitingDeleteOverlay extends StatelessWidget {
  final PlayerDropCallback onPlayerDrop;

  const WaitingDeleteOverlay({super.key, required this.onPlayerDrop});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);

    return DragTarget<PlayerDragData>(
      onWillAcceptWithDetails: (details) => details.data.sectionIndex != -1,
      onAcceptWithDetails: (details) => onPlayerDrop(
        context,
        details.data,
        null,
        'unassigned_area_delete_overlay',
        PlayerSectionKind.drop.value,
        -1,
        -1,
      ),
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: isHovering
                ? Colors.black.withAlpha(50)
                : Colors.black.withAlpha(25),
            borderRadius: BorderRadius.circular(12.0),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.delete,
            color: Colors.white,
            size: isTablet ? 50.0 : 30.0,
          ),
        );
      },
    );
  }
}
