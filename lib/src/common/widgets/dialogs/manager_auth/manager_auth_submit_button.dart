import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 관리자 인증 다이얼로그의 확인 버튼 위젯. 검증 중에는 로딩 표시로 바뀝니다.
class ManagerAuthSubmitButton extends StatelessWidget {
  final bool isVerifying;
  final VoidCallback onPressed;

  const ManagerAuthSubmitButton({
    super.key,
    required this.isVerifying,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return SizedBox(
      width: double.infinity,
      height: isLandscape ? 42 : 50,
      child: ElevatedButton(
        onPressed: isVerifying ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: baseColors.primaryAccent,
          foregroundColor: baseColors.sliderIndicatorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isVerifying
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: baseColors.primaryAccent,
                ),
              )
            : const Text(
                '확인',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
