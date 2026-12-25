import 'package:flutter/material.dart';

/// 전체화면 모드 전용 Scaffold. 노치/제스처 영역을 피하고, 뒤로가기 시 앱 종료 대신 전체화면을 해제합니다.
class FullScreenScaffold extends StatelessWidget {
  const FullScreenScaffold({
    super.key,
    required this.backgroundColor,
    required this.onExitFullScreen,
    required this.child,
  });

  final Color backgroundColor;
  final VoidCallback onExitFullScreen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          onExitFullScreen();
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(child: child),
      ),
    );
  }
}
