import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/option_constants.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/providers/options_provider.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_card.dart';
import 'package:provider/provider.dart';

/// 코트 수 설정 위젯.
class CourtSettings extends StatelessWidget {
  final double iconAndFontSize;

  const CourtSettings({super.key, required this.iconAndFontSize});

  @override
  Widget build(BuildContext context) {
    final optionsProvider = context.watch<OptionsProvider>();
    // 좌측 메뉴 등에서 코트 배치가 바뀌면 코트 수 하한 안내도 함께 갱신되도록 선별 구독
    final lastOccupiedCourtNumber = context.select<PlayersProvider, int>(
      (p) => p.lastOccupiedAssignedCourtNumber,
    );
    final baseColors = context.baseColors;
    final dynamicText = baseColors.textPrimary;
    final dynamicPrimary = baseColors.primaryAccent;
    final dynamicDarkAccent = baseColors.darkAccent;
    final dynamicInactiveTrack = baseColors.inactiveTrack;
    final dynamicThumb = baseColors.thumbColor;

    return SettingCard(
      margin: const EdgeInsets.only(bottom: 24.0, top: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '코트 수 설정',
                  style: TextStyle(
                    fontSize: iconAndFontSize,
                    fontWeight: FontWeight.bold,
                    color: dynamicText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: dynamicPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${optionsProvider.numberOfSections}개',
                  style: TextStyle(
                    fontSize: iconAndFontSize,
                    fontWeight: FontWeight.bold,
                    color: dynamicDarkAccent,
                  ),
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: dynamicPrimary,
              inactiveTrackColor: dynamicInactiveTrack,
              thumbColor: dynamicThumb,
              overlayColor: dynamicPrimary.withValues(alpha: 0.2),
              valueIndicatorColor: dynamicPrimary,
              trackHeight: 6.0,
            ),
            child: Slider(
              value: optionsProvider.numberOfSections.toDouble(),
              min: OptionConstants.minNumberOfSections.toDouble(),
              max: OptionConstants.maxNumberOfSections.toDouble(),
              divisions:
                  OptionConstants.maxNumberOfSections -
                  OptionConstants.minNumberOfSections,
              label: optionsProvider.numberOfSections.round().toString(),
              onChanged: (double value) {
                final options = context.read<OptionsProvider>();
                final players = context.read<PlayersProvider>();
                // 선수가 배정된 코트가 사라지지 않도록, 선수가 있는 마지막 코트까지만 줄일 수 있습니다.
                final int newNumberOfSections = math.max(
                  value.round(),
                  players.lastOccupiedAssignedCourtNumber,
                );
                if (newNumberOfSections == options.numberOfSections) {
                  return;
                }
                options.setNumberOfSections(newNumberOfSections);
                players.updateAssignedPlayersListCount(newNumberOfSections);
              },
            ),
          ),
          if (lastOccupiedCourtNumber > OptionConstants.minNumberOfSections)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '$lastOccupiedCourtNumber번 코트에 선수가 있어 '
                '$lastOccupiedCourtNumber개 미만으로 줄일 수 없습니다',
                style: TextStyle(
                  fontSize: iconAndFontSize * 0.7,
                  color: baseColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
