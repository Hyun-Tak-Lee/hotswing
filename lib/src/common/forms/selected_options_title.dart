import 'package:flutter/material.dart';
import 'package:realm/realm.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 선택된 옵션을 칩 목록으로 표시하는 타이틀 위젯.
class SelectedOptionsTitle extends StatelessWidget {
  const SelectedOptionsTitle({
    super.key,
    required this.title,
    required this.selectedOptions,
    required this.options,
    required this.optionsId,
    required this.labelFontSize,
    required this.chipFontSize,
    required this.onDeleted,
  });

  final String title;
  final List<ObjectId> selectedOptions;
  final List<String> options;
  final List<ObjectId> optionsId;
  final double labelFontSize;
  final double chipFontSize;
  final ValueChanged<ObjectId> onDeleted;

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    if (selectedOptions.isEmpty) {
      return Text(
        title,
        style: TextStyle(
          color: baseColors.textSecondary,
          fontWeight: FontWeight.normal,
          fontSize: labelFontSize,
        ),
      );
    }

    final sortedSelected = List<ObjectId>.from(selectedOptions)
      ..sort((a, b) {
        final indexA = optionsId.indexOf(a);
        final indexB = optionsId.indexOf(b);
        return indexA.compareTo(indexB);
      });

    final List<Widget> selectedChips = [];
    for (final ObjectId selectedId in sortedSelected) {
      final int index = optionsId.indexOf(selectedId);
      if (index != -1) {
        selectedChips.add(
          Chip(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0.0),
            labelPadding: const EdgeInsets.symmetric(horizontal: 2.0),
            label: Text(
              options[index],
              style: TextStyle(fontSize: chipFontSize),
            ),
            onDeleted: () => onDeleted(selectedId),
          ),
        );
      }
    }

    return Wrap(spacing: 4.0, runSpacing: 4.0, children: selectedChips);
  }
}
