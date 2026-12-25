import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_section_header.dart';

/// 헤더를 눌러 내용을 펼치거나 접을 수 있는 설정 섹션 위젯.
class SettingSection extends StatelessWidget {
  final String title;
  final double headerFontSize;
  final bool isExpanded;
  final VoidCallback onToggle;
  final double bottomSpacing;
  final Widget child;

  const SettingSection({
    super.key,
    required this.title,
    required this.headerFontSize,
    required this.isExpanded,
    required this.onToggle,
    required this.child,
    this.bottomSpacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingSectionHeader(
          title: title,
          fontSize: headerFontSize,
          isExpanded: isExpanded,
          onToggle: onToggle,
          colorScheme: context.colorScheme,
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: child,
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}
