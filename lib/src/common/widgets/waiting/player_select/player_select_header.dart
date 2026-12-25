import 'package:flutter/material.dart';
import 'package:hotswing/src/common/widgets/waiting/waiting_sort_menu.dart';
import 'package:hotswing/src/enums/widget_feature.dart';

/// 플레이어 선택 바텀시트의 제목, 인원수, 정렬 메뉴, 닫기 버튼을 표시하는 헤더 위젯.
class PlayerSelectHeader extends StatelessWidget {
  final String title;
  final int count;
  final SortCriterion sortCriterion;
  final ValueChanged<SortCriterion> onSortChanged;

  const PlayerSelectHeader({
    super.key,
    required this.title,
    required this.count,
    required this.sortCriterion,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8.0),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 3.0,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              '$count명',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const Spacer(),
          WaitingSortMenu(
            isTablet: false,
            sortCriterion: sortCriterion,
            onSortSelected: onSortChanged,
            borderRadius: 12.0,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44.0),
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withAlpha(150),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.sort_rounded,
                    size: 20.0,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    sortCriterion == SortCriterion.name ? '이름순' : '경기순',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4.0),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 24.0),
            onPressed: () => Navigator.of(context).pop(),
            constraints: const BoxConstraints(minWidth: 44.0, minHeight: 44.0),
            padding: const EdgeInsets.all(10.0),
            tooltip: '닫기',
          ),
        ],
      ),
    );
  }
}
