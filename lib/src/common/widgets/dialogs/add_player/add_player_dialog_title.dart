import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_role_toggles.dart';

/// 플레이어 추가/수정 다이얼로그의 제목과 역할 토글을 표시하는 헤더 위젯.
class AddPlayerDialogTitle extends StatelessWidget {
  final bool isEditMode;
  final bool isGuest;
  final bool isManager;
  final bool isLoaded;
  final ValueChanged<bool> onGuestChanged;
  final ValueChanged<bool> onManagerChanged;

  const AddPlayerDialogTitle({
    super.key,
    required this.isEditMode,
    required this.isGuest,
    required this.isManager,
    required this.isLoaded,
    required this.onGuestChanged,
    required this.onManagerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final dialogColors = context.dialogColors;
    final textTheme = Theme.of(context).textTheme;
    final titleStyle = ResponsiveUtils.getResponsiveStyle(
      context,
      textTheme.headlineSmall,
    )?.copyWith(fontWeight: FontWeight.bold, color: baseColors.textPrimary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isManager
              ? [
                  dialogColors.dialogTitleManagerBgStart,
                  dialogColors.dialogTitleManagerBgEnd,
                ]
              : [
                  dialogColors.dialogTitleBgStart,
                  dialogColors.dialogTitleBgEnd,
                ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${isGuest ? '게스트' : '회원'} ${isEditMode ? '수정' : '추가'}',
                style: titleStyle,
              ),
            ),
          ),
          // 기존 게스트를 수정할 때는 역할 변경 불가 (기존 동작 유지)
          if (!(isEditMode && isGuest))
            PlayerRoleToggles(
              showGuestToggle: !isEditMode,
              isGuest: isGuest,
              isManager: isManager,
              enabled: !isLoaded,
              onGuestChanged: onGuestChanged,
              onManagerChanged: onManagerChanged,
            ),
        ],
      ),
    );
  }
}
