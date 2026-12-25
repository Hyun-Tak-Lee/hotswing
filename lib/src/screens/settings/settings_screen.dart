import 'package:flutter/material.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/screens/settings/widgets/sections/court_settings.dart';
import 'package:hotswing/src/screens/settings/widgets/sections/matching_settings.dart';
import 'package:hotswing/src/screens/settings/widgets/sections/member_settings.dart';
import 'package:hotswing/src/screens/settings/widgets/sections/theme_settings.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_section.dart';

/// 테마 모드, 코트 수, 매칭 알고리즘 가중치 및 비활동 멤버 정리 등 환경설정을 관리하는 화면 위젯.
class SettingsScreen extends StatefulWidget {
  /// [SettingsScreen] 생성자.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isThemeExpanded = true;
  bool _isCourtExpanded = true;
  bool _isMatchingExpanded = true;
  bool _isPlayerExpanded = true;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveUtils.isTablet(context);
    final textScale = ResponsiveUtils.getTextScale(context);
    final iconAndFontSize = (isTablet ? 24.0 : 18.0) * textScale;
    final headerFontSize = iconAndFontSize * 1.2;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 32.0 : 16.0,
          vertical: 24.0,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return SettingSection(
                title: '테마 설정',
                headerFontSize: headerFontSize,
                isExpanded: _isThemeExpanded,
                onToggle: () =>
                    setState(() => _isThemeExpanded = !_isThemeExpanded),
                child: ThemeSettings(iconAndFontSize: iconAndFontSize),
              );
            case 1:
              return SettingSection(
                title: '코트 관리',
                headerFontSize: headerFontSize,
                isExpanded: _isCourtExpanded,
                onToggle: () =>
                    setState(() => _isCourtExpanded = !_isCourtExpanded),
                child: CourtSettings(iconAndFontSize: iconAndFontSize),
              );
            case 2:
              return SettingSection(
                title: '매칭 조건 설정',
                headerFontSize: headerFontSize,
                isExpanded: _isMatchingExpanded,
                onToggle: () =>
                    setState(() => _isMatchingExpanded = !_isMatchingExpanded),
                child: MatchingSettings(iconAndFontSize: iconAndFontSize),
              );
            case 3:
              return SettingSection(
                title: '멤버 관리',
                headerFontSize: headerFontSize,
                isExpanded: _isPlayerExpanded,
                onToggle: () =>
                    setState(() => _isPlayerExpanded = !_isPlayerExpanded),
                bottomSpacing: 32.0,
                child: MemberSettings(iconAndFontSize: iconAndFontSize),
              );
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
