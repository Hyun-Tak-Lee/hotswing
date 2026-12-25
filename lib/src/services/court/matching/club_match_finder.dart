import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_score_calculator.dart';
import 'package:realm/realm.dart';

/// 교류전에서 그룹 라벨을 기준으로 코트에 배정할 선수를 선택하는 클래스.
class ClubMatchFinder {
  final MatchScoreCalculator _scorer;
  final MatchCandidateSelector _selector;

  /// 점수 계산기와 후보 선택기를 받아 생성합니다.
  const ClubMatchFinder(this._scorer, this._selector);

  /// 현재 코트 상태에 따른 분기로 적절한 매칭 결과를 반환합니다.
  List<Player> findPlayers({
    required List<Player> availablePlayers,
    required List<Player> currentPlayersOnCourt,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    switch (currentPlayersOnCourt.length) {
      case 1:
        return _assignForOnePlayerOnCourtForClubMatch(
          unassignedPlayers: availablePlayers,
          currentPlayersOnCourt: currentPlayersOnCourt,
          playerGroupLabels: playerGroupLabels,
        );
      case 2:
        return _getBestMatchSecondPairForClubMatch(
          unassignedPlayers: availablePlayers,
          firstTeamPlayers: currentPlayersOnCourt,
          playerGroupLabels: playerGroupLabels,
        );
      case 3:
        final fourthPlayer = _getBestMatchForThreePlayersForClubMatch(
          existingPlayers: currentPlayersOnCourt,
          unassignedPlayers: availablePlayers,
          playerGroupLabels: playerGroupLabels,
        );
        return fourthPlayer != null ? [fourthPlayer] : [];
      default:
        return _assignForEmptyCourtForClubMatch(
          unassignedPlayers: availablePlayers,
          playerGroupLabels: playerGroupLabels,
        );
    }
  }

  List<Player> _assignForEmptyCourtForClubMatch({
    required List<Player> unassignedPlayers,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    final pairs = _generateScoredPairsForClubMatch(
      players: unassignedPlayers,
      playerGroupLabels: playerGroupLabels,
    );
    if (pairs.isEmpty) return [];

    final firstTeam = _selector.selectTop<List<Player>>(pairs);
    if (firstTeam == null || firstTeam.isEmpty) return [];
    if (!playerGroupLabels.containsKey(firstTeam.first.id)) return [];

    final firstTeamIds = firstTeam.map((p) => p.id).toSet();
    final remainingPlayers = unassignedPlayers
        .where((p) => !firstTeamIds.contains(p.id))
        .toList();

    final secondTeam = _getBestMatchSecondPairForClubMatch(
      unassignedPlayers: remainingPlayers,
      firstTeamPlayers: firstTeam,
      playerGroupLabels: playerGroupLabels,
    );

    return [...firstTeam, ...secondTeam];
  }

  List<Player> _assignForOnePlayerOnCourtForClubMatch({
    required List<Player> unassignedPlayers,
    required List<Player> currentPlayersOnCourt,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    final firstPlayer = currentPlayersOnCourt.first;
    final firstPlayerGroup = playerGroupLabels[firstPlayer.id];
    if (firstPlayerGroup == null) return [];

    final secondPlayer = _getBestMatchPartnerForClubMatch(
      targetPlayer: firstPlayer,
      unassignedPlayers: unassignedPlayers,
      playerGroupLabels: playerGroupLabels,
    );
    if (secondPlayer == null) return [];

    final firstTeam = [firstPlayer, secondPlayer];
    final remainingPlayers = unassignedPlayers
        .where((p) => p.id != secondPlayer.id)
        .toList();

    final secondTeam = _getBestMatchSecondPairForClubMatch(
      unassignedPlayers: remainingPlayers,
      firstTeamPlayers: firstTeam,
      playerGroupLabels: playerGroupLabels,
    );

    return [secondPlayer, ...secondTeam];
  }

  Player? _getBestMatchPartnerForClubMatch({
    required Player targetPlayer,
    required List<Player> unassignedPlayers,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    final targetGroup = playerGroupLabels[targetPlayer.id];
    if (targetGroup == null) return null;

    final candidates = <MatchCandidate<Player>>[];
    for (var player in unassignedPlayers) {
      if (playerGroupLabels[player.id] == targetGroup) {
        double score = _scorer.calculatePairScore(targetPlayer, player);
        candidates.add(MatchCandidate(player, score));
      }
    }

    if (candidates.isEmpty) return null;
    return _selector.selectTop<Player>(candidates);
  }

  List<Player> _getBestMatchSecondPairForClubMatch({
    required List<Player> unassignedPlayers,
    required List<Player> firstTeamPlayers,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    final firstTeamGroups = firstTeamPlayers
        .map((p) => playerGroupLabels[p.id])
        .whereType<String>()
        .toSet();

    final eligiblePlayers = unassignedPlayers
        .where((p) => !firstTeamGroups.contains(playerGroupLabels[p.id]))
        .toList();

    if (eligiblePlayers.length < 2) return [];

    final pairsWithScore = _generateScoredPairsForClubMatch(
      players: eligiblePlayers,
      playerGroupLabels: playerGroupLabels,
    );

    if (pairsWithScore.isEmpty) return [];

    _scorer.applyTeamMatchModifiers(pairsWithScore, firstTeamPlayers);

    return _selector.selectTop<List<Player>>(pairsWithScore) ?? [];
  }

  Player? _getBestMatchForThreePlayersForClubMatch({
    required List<Player> existingPlayers,
    required List<Player> unassignedPlayers,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    if (unassignedPlayers.isEmpty || existingPlayers.length < 3) return null;

    // 1. 코트 위 플레이어들의 그룹별 인원수 계산
    final groupCounts = <String, int>{};
    for (var p in existingPlayers) {
      final g = playerGroupLabels[p.id];
      if (g != null) {
        groupCounts[g] = (groupCounts[g] ?? 0) + 1;
      }
    }

    // 2. 2대1 구조에서 1명만 있는 그룹(targetGroup) 찾기
    // 코트 위에 2명인 그룹이 없으면 매칭을 진행하지 않음
    if (!groupCounts.values.contains(2)) return null;

    String? targetGroup;
    for (var entry in groupCounts.entries) {
      if (entry.value == 1) {
        targetGroup = entry.key;
        break;
      }
    }

    if (targetGroup == null) return null;

    // 1명만 있는 그룹에 속한 코트 위 플레이어(partner) 식별
    final partner = existingPlayers.firstWhere(
      (p) => playerGroupLabels[p.id] == targetGroup,
      orElse: () => existingPlayers.first,
    );

    // 상대 팀 2명 (2명인 그룹의 플레이어들)
    final opponents = existingPlayers.where((p) => p.id != partner.id).toList();

    // 3. 대기자 중 targetGroup과 동일한 그룹의 플레이어 후보 필터링 및 점수 계산
    final candidates = <MatchCandidate<Player>>[];
    for (var candidate in unassignedPlayers) {
      final candGroup = playerGroupLabels[candidate.id];
      if (candGroup == targetGroup) {
        double score = _scorer.calculatePairScore(partner, candidate);
        score += _scorer.calculatePlayedWithPenalty(candidate, opponents);
        score += _scorer.calculateTeamGenderBonus(opponents, [
          partner,
          candidate,
        ]);
        score += _scorer.calculateTeamRateBonus(opponents, [
          partner,
          candidate,
        ]);

        candidates.add(MatchCandidate(candidate, score));
      }
    }

    if (candidates.isEmpty) return null;
    return _selector.selectTop<Player>(candidates);
  }

  List<MatchCandidate<List<Player>>> _generateScoredPairsForClubMatch({
    required List<Player> players,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    final List<MatchCandidate<List<Player>>> pairsWithScore = [];
    final length = players.length;

    for (int i = 0; i < length; i++) {
      final playerA = players[i];
      final groupA = playerGroupLabels[playerA.id];
      if (groupA == null) continue;

      for (int j = i + 1; j < length; j++) {
        final playerB = players[j];
        final groupB = playerGroupLabels[playerB.id];
        if (groupB == null) continue;

        if (groupA == groupB) {
          pairsWithScore.add(
            MatchCandidate([
              playerA,
              playerB,
            ], _scorer.calculatePairScore(playerA, playerB)),
          );
        }
      }
    }
    return pairsWithScore;
  }
}
