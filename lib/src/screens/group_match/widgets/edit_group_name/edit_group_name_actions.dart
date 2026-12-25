import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 그룹 이름 변경 다이얼로그의 취소/저장 버튼 위젯.
class EditGroupNameActions extends StatelessWidget {
  final Color groupColor;
  final VoidCallback onSave;

  const EditGroupNameActions({
    super.key,
    required this.groupColor,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              side: BorderSide(
                color: baseColors.textSecondary.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              '취소',
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: baseColors.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(
            onPressed: onSave,
            style: FilledButton.styleFrom(
              backgroundColor: groupColor,
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
            child: const Text(
              '저장',
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
