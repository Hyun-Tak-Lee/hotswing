import 'package:flutter/material.dart';

/// 선택할 대기 멤버가 없을 때 표시하는 안내 위젯.
class EmptyWaitingPlayerView extends StatelessWidget {
  const EmptyWaitingPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 40.0,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 8.0),
          Text(
            '대기 중인 멤버가 없습니다.',
            style: TextStyle(
              fontSize: 14.0,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
