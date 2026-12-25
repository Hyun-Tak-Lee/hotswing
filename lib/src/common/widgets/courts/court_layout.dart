import 'package:flutter/widgets.dart';

/// 화면 방향과 기기 종류에 따라 계산된 코트 카드 한 장의 크기.
class CourtLayout {
  final double courtWidth;
  final double courtHeight;

  const CourtLayout._({required this.courtWidth, required this.courtHeight});

  /// 코트 목록 영역의 [constraints]로부터 코트 카드 크기를 계산합니다.
  factory CourtLayout.resolve({
    required BoxConstraints constraints,
    required bool isLandscape,
    required bool isTablet,
  }) {
    final double maxHeight = constraints.maxHeight;
    final double courtWidth = isLandscape
        ? (isTablet
              ? ((maxHeight - 66.0) * 1.15 + 20.0).clamp(380.0, 520.0)
              : ((maxHeight - 54.0) * 1.05 + 20.0).clamp(260.0, 360.0))
        : (constraints.maxWidth - 20.0);

    final double courtHeight = isLandscape
        ? maxHeight
        : (isTablet
              ? (courtWidth * 0.95).clamp(320.0, 500.0)
              : (courtWidth * 0.95).clamp(260.0, 380.0));

    return CourtLayout._(courtWidth: courtWidth, courtHeight: courtHeight);
  }
}
