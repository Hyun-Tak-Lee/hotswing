import 'package:flutter_test/flutter_test.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/player/player_service.dart';
import 'package:realm/realm.dart';

void main() {
  final service = PlayerService();

  /// 이름 순으로 그룹 순서가 정해지므로, 이름으로 그룹 인덱스를 제어합니다.
  Map<ObjectId, Player> buildGroups(List<List<String>> groupNames) {
    final players = <ObjectId, Player>{};
    for (final names in groupNames) {
      final ids = [for (final _ in names) ObjectId()];
      for (int i = 0; i < names.length; i++) {
        players[ids[i]] = Player(
          ids[i],
          names[i],
          'user',
          2000,
          'C',
          '남',
          groups: ids.where((id) => id != ids[i]),
        );
      }
    }
    return players;
  }

  String keyOf(Map<ObjectId, Player> players, String memberName) {
    final member = players.values.firstWhere((p) => p.name == memberName);
    return service.generateGroupKey([member.id, ...member.groups]);
  }

  String labelOf(
    String memberName, {
    required Map<ObjectId, Player> players,
    required Map<String, String> names,
  }) {
    final info = service.calculateGroupInfo(
      players: players,
      customGroupNames: names,
    );
    final member = players.values.firstWhere((p) => p.name == memberName);
    return info[member.id]!.label;
  }

  group('PlayerService.calculateGroupInfo 라벨 중복 방지', () {
    test('사용자 지정 이름이 없으면 A, B, C 순서로 부여된다', () {
      final players = buildGroups([
        ['가1', '가2'],
        ['나1', '나2'],
        ['다1', '다2'],
      ]);
      final names = <String, String>{};

      expect(labelOf('가1', players: players, names: names), 'A');
      expect(labelOf('나1', players: players, names: names), 'B');
      expect(labelOf('다1', players: players, names: names), 'C');
    });

    test('기본 라벨이 다른 그룹의 사용자 지정 이름과 겹치면 다음 라벨로 넘어간다', () {
      final players = buildGroups([
        ['가1', '가2'],
        ['나1', '나2'],
        ['다1', '다2'],
      ]);
      // 세 번째 그룹이 첫 번째 그룹의 기본 라벨 "A"를 이름으로 사용
      final names = {keyOf(players, '다1'): 'A'};

      expect(labelOf('다1', players: players, names: names), 'A');
      expect(labelOf('가1', players: players, names: names), 'B');
      expect(labelOf('나1', players: players, names: names), 'C');
    });

    test('두 그룹에 같은 사용자 지정 이름이 저장되어 있으면 뒤 그룹은 기본 라벨로 대체되고 저장값이 정리된다', () {
      final players = buildGroups([
        ['가1', '가2'],
        ['나1', '나2'],
      ]);
      final firstKey = keyOf(players, '가1');
      final secondKey = keyOf(players, '나1');
      final names = {firstKey: '청팀', secondKey: '청팀'};
      var obsoleteNotified = false;

      final info = service.calculateGroupInfo(
        players: players,
        customGroupNames: names,
        onObsoleteNamesFound: () => obsoleteNotified = true,
      );
      final first = players.values.firstWhere((p) => p.name == '가1');
      final second = players.values.firstWhere((p) => p.name == '나1');

      expect(info[first.id]!.label, '청팀');
      expect(info[second.id]!.label, 'B');
      expect(names, {firstKey: '청팀'});
      expect(obsoleteNotified, isTrue);
    });

    test('존재하지 않는 그룹의 이름은 정리되고, 유효한 이름은 유지된다', () {
      final players = buildGroups([
        ['가1', '가2'],
      ]);
      final validKey = keyOf(players, '가1');
      final names = {validKey: '불꽃', 'ghost-key': '유령'};

      expect(labelOf('가1', players: players, names: names), '불꽃');
      expect(names, {validKey: '불꽃'});
    });
  });
}
