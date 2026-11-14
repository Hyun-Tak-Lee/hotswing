import 'package:flutter_test/flutter_test.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/court_slot_service.dart';
import 'package:realm/realm.dart';

void main() {
  const service = CourtSlotService();

  Player player(String name) =>
      Player(ObjectId(), name, 'user', 2000, 'C', '남');

  List<Player?> emptyCourt() => List<Player?>.filled(4, null);

  group('CourtSlotService.lastOccupiedCourtNumber', () {
    test('모든 코트가 비어 있으면 0이다', () {
      expect(service.lastOccupiedCourtNumber([]), 0);
      expect(service.lastOccupiedCourtNumber([emptyCourt(), emptyCourt()]), 0);
    });

    test('선수가 한 명이라도 있는 마지막 코트 번호를 반환한다', () {
      final courts = [
        emptyCourt(),
        [null, player('가'), null, null],
        emptyCourt(),
      ];

      expect(service.lastOccupiedCourtNumber(courts), 2);
    });

    test('여러 코트에 선수가 있으면 가장 뒤 코트 기준이다', () {
      final courts = [
        [player('가'), null, null, null],
        emptyCourt(),
        [null, null, null, player('나')],
        emptyCourt(),
      ];

      expect(service.lastOccupiedCourtNumber(courts), 3);
    });
  });
}
