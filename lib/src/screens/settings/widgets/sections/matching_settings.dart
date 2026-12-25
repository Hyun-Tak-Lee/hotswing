import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/option_constants.dart';
import 'package:hotswing/src/providers/options_provider.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_int_slider_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_slider_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_switch_tile.dart';
import 'package:provider/provider.dart';

/// 매칭 알고리즘 가중치 및 운영진 대기 설정 위젯.
class MatchingSettings extends StatelessWidget {
  final double iconAndFontSize;

  const MatchingSettings({super.key, required this.iconAndFontSize});

  @override
  Widget build(BuildContext context) {
    final optionsProvider = context.watch<OptionsProvider>();

    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Column(
        children: [
          SettingCard(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: SettingSwitchTile(
              title: '운영진 대기 (교류전 제외)',
              value: optionsProvider.reserveManager,
              onChanged: (bool value) {
                context.read<OptionsProvider>().setReserveManager(value);
              },
              iconAndFontSize: iconAndFontSize,
            ),
          ),
          SettingSliderCard(
            title: '실력 매칭',
            leftText: '2명씩 균등',
            rightText: '4인 균등',
            value: optionsProvider.skillWeight,
            onChanged: (double value) =>
                context.read<OptionsProvider>().setSkillWeight(value),
            iconAndFontSize: iconAndFontSize,
          ),
          SettingSliderCard(
            title: '성별 분포',
            leftText: '남2여2 혼성',
            rightText: '단일 성별 위주',
            value: optionsProvider.genderWeight,
            onChanged: (double value) =>
                context.read<OptionsProvider>().setGenderWeight(value),
            iconAndFontSize: iconAndFontSize,
          ),
          SettingSliderCard(
            title: '대기 횟수 우선순위',
            leftText: '조합 우선',
            rightText: '대기 긴 사람 우선',
            value: optionsProvider.waitedWeight,
            onChanged: (double value) =>
                context.read<OptionsProvider>().setWaitedWeight(value),
            iconAndFontSize: iconAndFontSize,
          ),
          SettingSliderCard(
            title: '경기 횟수 보정',
            leftText: '무시',
            rightText: '균등한 경기 수 반영',
            value: optionsProvider.playedWeight,
            onChanged: (double value) =>
                context.read<OptionsProvider>().setPlayedWeight(value),
            iconAndFontSize: iconAndFontSize,
          ),
          SettingSliderCard(
            title: '중복 매칭 피하기',
            leftText: '무시',
            rightText: '다양한 사람과 매칭',
            value: optionsProvider.playedWithWeight,
            onChanged: (double value) =>
                context.read<OptionsProvider>().setPlayedWithWeight(value),
            iconAndFontSize: iconAndFontSize,
          ),
          SettingIntSliderCard(
            title: '무작위 수치',
            leftText: '최적 조합',
            rightText: '랜덤성 부여',
            value: optionsProvider.randomPoolSize,
            min: OptionConstants.minRandomPoolSize,
            max: OptionConstants.maxRandomPoolSize,
            divisions:
                OptionConstants.maxRandomPoolSize -
                OptionConstants.minRandomPoolSize,
            unit: '',
            onChanged: (int value) =>
                context.read<OptionsProvider>().setRandomPoolSize(value),
            iconAndFontSize: iconAndFontSize,
          ),
        ],
      ),
    );
  }
}
