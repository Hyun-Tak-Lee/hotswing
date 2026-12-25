import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/option_constants.dart';
import 'package:hotswing/src/providers/options_provider.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_int_slider_card.dart';
import 'package:provider/provider.dart';

/// 미활동 멤버 정리 기간 설정 위젯.
class MemberSettings extends StatelessWidget {
  final double iconAndFontSize;

  const MemberSettings({super.key, required this.iconAndFontSize});

  @override
  Widget build(BuildContext context) {
    final optionsProvider = context.watch<OptionsProvider>();

    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 24.0),
      child: SettingIntSliderCard(
        title: '미활동 멤버 정리 기간',
        leftText: '${OptionConstants.minInactiveDays}일',
        rightText: '${OptionConstants.maxInactiveDays}일',
        value: optionsProvider.inactiveDaysThreshold,
        min: OptionConstants.minInactiveDays,
        max: OptionConstants.maxInactiveDays,
        divisions:
            (OptionConstants.maxInactiveDays -
                OptionConstants.minInactiveDays) ~/
            OptionConstants.inactiveDaysStep,
        unit: '일',
        onChanged: (int value) =>
            context.read<OptionsProvider>().setInactiveDaysThreshold(value),
        iconAndFontSize: iconAndFontSize,
      ),
    );
  }
}
