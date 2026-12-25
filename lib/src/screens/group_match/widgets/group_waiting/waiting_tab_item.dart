import 'package:hotswing/src/models/players/player.dart';

/// 교류전 대기 패널의 탭(그룹, 미할당) 항목 데이터 모델.
class WaitingTabItem {
  /// UI에 노출될 탭 라벨 (예: "그룹 A", "미할당").
  final String label;

  /// 그룹 탭 여부. 그룹 탭만 이름을 수정할 수 있습니다.
  final bool isGroup;

  /// 탭에 표시할 대기 선수 목록.
  final List<Player> players;

  /// [WaitingTabItem] 생성자.
  const WaitingTabItem({
    required this.label,
    required this.isGroup,
    required this.players,
  });
}
