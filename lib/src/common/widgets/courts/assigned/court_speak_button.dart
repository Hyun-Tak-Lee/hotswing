import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/courts/assigned/assigned_gradient_button.dart';
import 'package:hotswing/src/domain/court/court_speaker.dart';
import 'package:hotswing/src/models/players/player.dart';

/// 코트에 배정된 선수 이름을 음성으로 호명하는 버튼.
class CourtSpeakButton extends StatelessWidget {
  final int sectionIndex;
  final List<Player?> players;

  const CourtSpeakButton({
    super.key,
    required this.sectionIndex,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);

    return AssignedGradientButton(
      width: isTablet ? 50.0 : 40.0,
      height: isTablet ? 45.0 : 30.0,
      colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
      onTap: () {
        CourtSpeaker().speakPlayers(
          courtNumber: sectionIndex + 1,
          playerNames: players.whereType<Player>().map((p) => p.name).toList(),
        );
      },
      child: Icon(
        Icons.volume_up_rounded,
        size: isTablet ? 24.0 : 18.0,
        color: Colors.white,
      ),
    );
  }
}
