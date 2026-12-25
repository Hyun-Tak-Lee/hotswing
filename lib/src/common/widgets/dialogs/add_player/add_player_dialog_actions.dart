import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';

/// 플레이어 추가/수정 다이얼로그의 취소 버튼 위젯.
class AddPlayerCancelButton extends StatelessWidget {
  const AddPlayerCancelButton({super.key});

  @override
  Widget build(BuildContext context) {
    final dialogColors = context.dialogColors;
    final textTheme = Theme.of(context).textTheme;
    final buttonStyle = ResponsiveUtils.getResponsiveStyle(
      context,
      textTheme.titleMedium,
    );
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: dialogColors.dialogButtonCancelText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => Navigator.of(context).pop(),
      child: Text('취소', style: buttonStyle),
    );
  }
}

/// 플레이어 추가/수정 다이얼로그의 확인 버튼 위젯.
class AddPlayerSubmitButton extends StatelessWidget {
  final bool isEditMode;
  final bool isManager;
  final VoidCallback onPressed;

  const AddPlayerSubmitButton({
    super.key,
    required this.isEditMode,
    required this.isManager,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final playerColors = context.playerColors;
    final dialogColors = context.dialogColors;
    final textTheme = Theme.of(context).textTheme;
    final buttonStyle = ResponsiveUtils.getResponsiveStyle(
      context,
      textTheme.titleMedium,
    );
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isManager
            ? dialogColors.dialogTitleManagerBgEnd
            : dialogColors.dialogButtonConfirmBg,
        foregroundColor: isManager
            ? (Theme.of(context).brightness == Brightness.dark
                  ? playerColors.roleManager
                  : Colors.brown[900])
            : dialogColors.dialogButtonConfirmText,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      onPressed: onPressed,
      child: Text(isEditMode ? '수정' : '추가', style: buttonStyle),
    );
  }
}
