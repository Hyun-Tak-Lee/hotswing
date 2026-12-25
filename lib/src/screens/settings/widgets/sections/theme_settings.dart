import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/providers/options_provider.dart';
import 'package:hotswing/src/providers/theme_provider.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_switch_tile.dart';
import 'package:provider/provider.dart';

/// 화면 모드 및 화면 상시 켜짐 설정 위젯.
class ThemeSettings extends StatelessWidget {
  final double iconAndFontSize;

  const ThemeSettings({super.key, required this.iconAndFontSize});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final optionsProvider = context.watch<OptionsProvider>();
    final dynamicText = context.baseColors.textPrimary;

    return SettingCard(
      margin: const EdgeInsets.only(bottom: 24.0, top: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '화면 모드 설정',
            style: TextStyle(
              fontSize: iconAndFontSize,
              fontWeight: FontWeight.bold,
              color: dynamicText,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text('시스템 설정'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('라이트 모드'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('다크 모드'),
                  icon: Icon(Icons.dark_mode),
                ),
              ],
              selected: <ThemeMode>{themeProvider.themeMode},
              onSelectionChanged: (Set<ThemeMode> newSelection) {
                context.read<ThemeProvider>().setThemeMode(newSelection.first);
              },
              showSelectedIcon: false,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 32.0),
          SettingSwitchTile(
            title: '화면 항상 켜기',
            subtitle: '경기 운영 중 화면이 꺼지지 않도록 유지합니다',
            value: optionsProvider.keepScreenOn,
            onChanged: (bool value) {
              context.read<OptionsProvider>().setKeepScreenOn(value);
            },
            iconAndFontSize: iconAndFontSize,
          ),
        ],
      ),
    );
  }
}
