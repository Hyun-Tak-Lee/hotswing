import 'package:flutter/material.dart';

/// 코트에 멤버가 배치된 상태에서 개인전/교류전 전환을 시도할 때 표시하는 안내 다이얼로그.
class MatchTypeConflictDialog extends StatelessWidget {
  const MatchTypeConflictDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
          SizedBox(width: 8),
          Text('매칭 방식 전환 불가', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: const Text(
        '코트에 멤버가 배치되었을 경우 모드 변경이 불가능합니다',
        style: TextStyle(fontSize: 15, height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            '확인',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
