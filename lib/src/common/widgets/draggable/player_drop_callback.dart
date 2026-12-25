import 'package:flutter/widgets.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/player_drag_data.dart';

/// 코트 또는 대기 패널에 플레이어를 드롭했을 때 호출되는 콜백.
typedef PlayerDropCallback =
    Function(
      BuildContext context,
      PlayerDragData data,
      Player? targetPlayer,
      dynamic targetSectionId,
      String targetSectionKind,
      int targetSectionIndex,
      int targetSubIndex,
    );
