import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';

/// 대기 코트 목록 끝에 표시되는 코트 추가 영역 위젯.
class AddStandbyCourtButton extends StatelessWidget {
  final bool isLandscape;
  final VoidCallback onTap;

  const AddStandbyCourtButton({
    super.key,
    required this.isLandscape,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final isTablet = ResponsiveUtils.isTablet(context);

    return Container(
      margin: const EdgeInsets.all(5.0),
      width: isLandscape ? (isTablet ? 200.0 : 120.0) : null,
      height: isLandscape ? double.infinity : (isTablet ? 150.0 : 100.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            courtColors.standbyZoneBgStart,
            courtColors.standbyZoneBgEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: courtColors.standbyZoneBorder, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.0),
          onTap: onTap,
          child: Center(
            child: Icon(
              Icons.add,
              size: isTablet ? 60.0 : 40.0,
              color: courtColors.standbyZoneIcon,
            ),
          ),
        ),
      ),
    );
  }
}
