/// 플레이어 카드가 배치된 영역의 크기에 비례하여 계산된 글자 크기와 여백.
class PlayerItemMetrics {
  final double availHeight;
  final double nameFontSize;
  final double skillFontSize;
  final double detailFontSize;
  final double spacing;
  final double verticalPadding;

  const PlayerItemMetrics._({
    required this.availHeight,
    required this.nameFontSize,
    required this.skillFontSize,
    required this.detailFontSize,
    required this.spacing,
    required this.verticalPadding,
  });

  /// 배치 영역([width], [height])과 코트 내부 여부([isCourtPanel])로 크기를 계산합니다.
  factory PlayerItemMetrics.resolve({
    required double width,
    required double height,
    required bool isCourtPanel,
    required bool isTablet,
  }) {
    // infinite/0 이하 높이와 너비에 대한 안전 장치
    final double availHeight = (height.isInfinite || height <= 0)
        ? (isTablet ? 160.0 : 140.0)
        : height;
    final double availWidth = (width.isInfinite || width <= 0)
        ? (isTablet ? 200.0 : 150.0)
        : width;

    // 사이즈 비례 폰트 계산
    double nameFontSize;
    double skillFontSize;
    double detailFontSize = 0.0;

    if (isCourtPanel) {
      nameFontSize = isTablet ? availHeight * 0.26 : availHeight * 0.22;
      skillFontSize = isTablet ? availHeight * 0.19 : availHeight * 0.17;

      final double maxNameByWidth = isTablet
          ? availWidth * 0.22
          : availWidth * 0.16;
      if (nameFontSize > maxNameByWidth) {
        nameFontSize = maxNameByWidth;
        skillFontSize = nameFontSize * 0.85;
      }

      nameFontSize = nameFontSize.clamp(13.0, isTablet ? 32.0 : 19.0);
      skillFontSize = skillFontSize.clamp(11.0, isTablet ? 22.0 : 15.0);
    } else {
      nameFontSize = isTablet
          ? (availHeight * 0.20).clamp(13.0, 27.0)
          : (availHeight * 0.19).clamp(14.0, 21.0);
      skillFontSize = isTablet
          ? (nameFontSize * 0.85).clamp(11.0, 22.0)
          : (nameFontSize * 0.85).clamp(12.0, 16.5);
      detailFontSize = isTablet
          ? (availHeight * 0.135).clamp(11.0, 19.0)
          : (availHeight * 0.115).clamp(10.5, 13.5);

      final double maxNameByWidth = isTablet
          ? availWidth * 0.20
          : availWidth * 0.17;
      if (nameFontSize > maxNameByWidth) {
        nameFontSize = maxNameByWidth.clamp(12.0, isTablet ? 27.0 : 21.0);
        skillFontSize = isTablet
            ? (nameFontSize * 0.85).clamp(10.0, 22.0)
            : (nameFontSize * 0.85).clamp(11.0, 16.5);
        detailFontSize = isTablet
            ? (nameFontSize * 0.70).clamp(10.0, 19.0)
            : (nameFontSize * 0.65).clamp(9.5, 13.5);
      }
    }

    // 가로 너비 제약으로 인해 글자 크기(nameFontSize)가 줄어들 경우를 고려하여,
    // 간격과 여백을 최종 글자 크기에 비례하도록 동기화합니다.
    return PlayerItemMetrics._(
      availHeight: availHeight,
      nameFontSize: nameFontSize,
      skillFontSize: skillFontSize,
      detailFontSize: detailFontSize,
      spacing: (nameFontSize * 0.35).clamp(1.5, 12.0),
      verticalPadding: (nameFontSize * 0.25).clamp(0.0, 8.0),
    );
  }
}
