import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';

/// 플레이어 입력 폼의 항목 사이 구분선 위젯.
class FormSectionDivider extends StatelessWidget {
  const FormSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: ResponsiveUtils.isTablet(context) ? 18 : 14,
      thickness: 0.6,
      color: context.formColors.filterDivider,
    );
  }
}
