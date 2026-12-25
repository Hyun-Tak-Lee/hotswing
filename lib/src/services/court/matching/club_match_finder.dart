import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_finder.dart';
import 'package:realm/realm.dart';

/// 교류전 규칙으로 코트에 배정할 선수를 선택하는 클래스.
///
/// 같은 그룹 라벨끼리 한 팀이 되고, 서로 다른 그룹이 상대 팀이 됩니다.
class ClubMatchFinder extends MatchFinder {
  final Map<ObjectId, String> _playerGroupLabels;

  /// 점수 계산기, 후보 선택기, 선수별 그룹 라벨을 받아 생성합니다.
  const ClubMatchFinder(super.scorer, super.selector, this._playerGroupLabels);

  @override
  bool canPair(Player target, Player candidate) {
    final targetGroup = _playerGroupLabels[target.id];
    return targetGroup != null &&
        _playerGroupLabels[candidate.id] == targetGroup;
  }

  /// 첫 번째 팀과 다른 그룹의 선수 중에서 상대 팀을 선정합니다.
  @override
  List<Player> findSecondPair({
    required List<Player> availablePlayers,
    required List<Player> firstTeam,
  }) {
    final firstTeamGroups = firstTeam
        .map((p) => _playerGroupLabels[p.id])
        .whereType<String>()
        .toSet();

    return super.findSecondPair(
      availablePlayers: availablePlayers
          .where((p) => !firstTeamGroups.contains(_playerGroupLabels[p.id]))
          .toList(),
      firstTeam: firstTeam,
    );
  }

  /// 2대1 구조에서 1명만 있는 그룹의 선수를 파트너로 설정합니다.
  ///
  /// 코트 위에 2명인 그룹과 1명인 그룹이 함께 있지 않으면 null을 반환합니다.
  @override
  CourtTeamSplit? splitThreePlayers(List<Player> playersOnCourt) {
    final groupCounts = <String, int>{};
    for (final player in playersOnCourt) {
      final group = _playerGroupLabels[player.id];
      if (group != null) {
        groupCounts[group] = (groupCounts[group] ?? 0) + 1;
      }
    }
    if (!groupCounts.containsValue(2) || !groupCounts.containsValue(1)) {
      return null;
    }

    final partner = playersOnCourt.firstWhere(
      (p) => groupCounts[_playerGroupLabels[p.id]] == 1,
    );
    return (
      partner: partner,
      opponents: playersOnCourt.where((p) => p.id != partner.id).toList(),
    );
  }

  @override
  List<MatchCandidate<List<Player>>> generateScoredPairs(List<Player> players) {
    return [
      for (int i = 0; i < players.length; i++)
        for (int j = i + 1; j < players.length; j++)
          if (canPair(players[i], players[j]))
            MatchCandidate([
              players[i],
              players[j],
            ], scorer.calculatePairScore(players[i], players[j])),
    ];
  }
}
