import 'dart:math';
import 'package:hotswing/src/common/constants/court_constants.dart';
import 'package:hotswing/src/common/constants/matching_constants.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_score_calculator.dart';

/// 개인전 코트에 배정할 선수를 선택하는 클래스.
class SoloMatchFinder {
  final MatchScoreCalculator _scorer;
  final MatchCandidateSelector _selector;
  final Random _random;

  /// 점수 계산기, 후보 선택기, 난수 생성기를 받아 생성합니다.
  const SoloMatchFinder(this._scorer, this._selector, this._random);

  /// 현재 코트 상태에 따른 분기로 적절한 매칭 결과를 반환하는 헬퍼 메서드
  List<Player> findPlayers({
    required List<Player> availablePlayers,
    required List<Player> currentPlayersOnCourt,
  }) {
    if (availablePlayers.length + currentPlayersOnCourt.length <=
        CourtConstants.capacity) {
      return availablePlayers.toList();
    }

    switch (currentPlayersOnCourt.length) {
      case 1:
        return _assignForOnePlayerOnCourt(
          unassignedPlayers: availablePlayers,
          currentPlayersOnCourt: currentPlayersOnCourt,
        );
      case 2:
        return _getBestMatchSecondPair(
          unassignedPlayers: availablePlayers,
          firstTeamPlayers: currentPlayersOnCourt,
        );
      case 3:
        final fourthPlayer = _getBestMatchForThreePlayers(
          existingPlayers: currentPlayersOnCourt,
          unassignedPlayers: availablePlayers,
        );
        return fourthPlayer != null ? [fourthPlayer] : [];
      default:
        return _assignForEmptyCourt(unassignedPlayers: availablePlayers);
    }
  }

  /// 점수가 가장 높은 최적의 팀(페어) 하나를 반환합니다. (최상위 후보군 중 랜덤 선택)
  List<Player> _getBestMatchPair({required List<Player> unassignedPlayers}) {
    final pairs = _generateScoredPairs(unassignedPlayers);
    if (pairs.isEmpty) return [];
    return _selector.selectTop<List<Player>>(pairs) ?? [];
  }

  /// 1명이 이미 코트에 있을 때 추가 매칭을 수행하는 헬퍼 메서드
  List<Player> _assignForOnePlayerOnCourt({
    required List<Player> unassignedPlayers,
    required List<Player> currentPlayersOnCourt,
  }) {
    final secondPlayer = _getBestMatchForPlayer(
      targetPlayer: currentPlayersOnCourt.first,
      unassignedPlayers: unassignedPlayers,
    );
    if (secondPlayer == null) return [];

    final firstTeam = [currentPlayersOnCourt.first, secondPlayer];
    final remainingPlayers = unassignedPlayers
        .where((p) => p.id != secondPlayer.id)
        .toList();

    final secondTeam = _getBestMatchSecondPair(
      unassignedPlayers: remainingPlayers,
      firstTeamPlayers: firstTeam,
    );

    return [secondPlayer, ...secondTeam];
  }

  /// 첫 번째 팀과의 중복 플레이 횟수에 따라 패널티를 부여하여 두 번째 팀(페어) 선정
  List<Player> _getBestMatchSecondPair({
    required List<Player> unassignedPlayers,
    required List<Player> firstTeamPlayers,
  }) {
    if (unassignedPlayers.length < 2) return unassignedPlayers;

    final pairsWithScore = _generateScoredPairs(unassignedPlayers);

    _scorer.applyTeamMatchModifiers(pairsWithScore, firstTeamPlayers);

    if (pairsWithScore.isEmpty) return [];
    return _selector.selectTop<List<Player>>(pairsWithScore) ?? [];
  }

  /// 3명의 플레이어가 있을 때 3명 중 매칭 점수가 가장 높은 2명을 한 팀으로 가정한 뒤,
  /// 남은 1명의 파트너로 가장 적합한 1명을 반환 (상대팀 2명과의 중복 플레이 패널티 적용)
  Player? _getBestMatchForThreePlayers({
    required List<Player> existingPlayers,
    required List<Player> unassignedPlayers,
  }) {
    if (unassignedPlayers.isEmpty) return null;
    if (existingPlayers.length < 3) return null; // 방어 로직

    // 기존 플레이어 중 최적의 페어 탐색
    Player? bestOpponent1;
    Player? bestOpponent2;
    double bestExistingPairScore = -double.infinity;

    for (int i = 0; i < existingPlayers.length; i++) {
      for (int j = i + 1; j < existingPlayers.length; j++) {
        double score = _scorer.calculatePairScore(
          existingPlayers[i],
          existingPlayers[j],
        );
        if (score > bestExistingPairScore) {
          bestExistingPairScore = score;
          bestOpponent1 = existingPlayers[i];
          bestOpponent2 = existingPlayers[j];
        }
      }
    }

    // 나머지 1명을 파트너로 설정
    final partner = existingPlayers.firstWhere(
      (p) => p.id != bestOpponent1!.id && p.id != bestOpponent2!.id,
    );

    final candidates = <MatchCandidate<Player>>[];

    for (var candidate in unassignedPlayers) {
      // 그룹 매칭 유효성 검사
      if (!_isValidGroupCandidate(partner, candidate)) continue;

      double score = _scorer.calculatePairScore(partner, candidate);

      // 상대 팀 2명에 대한 매칭 페널티 및 성별 조합 보너스 합산 적용
      final opponents = [bestOpponent1!, bestOpponent2!];
      score += _scorer.calculatePlayedWithPenalty(candidate, opponents);
      score += _scorer.calculateTeamGenderBonus(opponents, [
        partner,
        candidate,
      ]);
      score += _scorer.calculateTeamRateBonus(opponents, [partner, candidate]);

      candidates.add(MatchCandidate(candidate, score));
    }

    if (candidates.isEmpty) return null;
    return _selector.selectTop<Player>(candidates);
  }

  /// 코트가 비어있을 때 4명을 완전히 새로 매칭하는 헬퍼 메서드
  List<Player> _assignForEmptyCourt({required List<Player> unassignedPlayers}) {
    // 최적의 첫 번째 팀 선정
    final firstTeam = _getBestMatchPair(unassignedPlayers: unassignedPlayers);

    if (firstTeam.isEmpty) return [];

    // 나머지 인원에서 두 번째 팀 선정
    final firstTeamIds = firstTeam.map((p) => p.id).toSet();
    final remainingPlayers = unassignedPlayers
        .where((p) => !firstTeamIds.contains(p.id))
        .toList();

    final secondTeam = _getBestMatchSecondPair(
      unassignedPlayers: remainingPlayers,
      firstTeamPlayers: firstTeam,
    );

    return [...firstTeam, ...secondTeam];
  }

  /// 특정 플레이어와 가장 매칭 점수가 높은 1명을 반환
  Player? _getBestMatchForPlayer({
    required Player targetPlayer,
    required List<Player> unassignedPlayers,
  }) {
    if (unassignedPlayers.isEmpty) return null;

    final candidates = <MatchCandidate<Player>>[];

    for (var player in unassignedPlayers) {
      // 그룹 매칭 유효성 검사
      if (!_isValidGroupCandidate(targetPlayer, player)) continue;

      double score = _scorer.calculatePairScore(targetPlayer, player);

      candidates.add(MatchCandidate(player, score));
    }

    if (candidates.isEmpty) return null;
    return _selector.selectTop<Player>(candidates);
  }

  /// 대상 플레이어(target)와 후보 플레이어(candidate)가 유효한 매칭 후보인지 확인
  bool _isValidGroupCandidate(Player target, Player candidate) {
    if (target.groups.isNotEmpty) {
      return target.groups.contains(candidate.id);
    }
    return candidate.groups.isEmpty;
  }

  /// 플레이어 리스트에서 가능한 모든 인접 조합을 생성하고 기본 점수를 매겨 정렬함
  List<MatchCandidate<List<Player>>> _generateScoredPairs(
    List<Player> players,
  ) {
    final sortedPlayers = List<Player>.from(players)..shuffle(_random);
    sortedPlayers.sort((a, b) => a.rate.compareTo(b.rate));

    final List<MatchCandidate<List<Player>>> pairsWithScore = [];

    for (int i = 0; i < sortedPlayers.length; i++) {
      final playerA = sortedPlayers[i];

      // 플레이어가 그룹에 속해있는 경우 상대 그룹 멤버와만 짝을 지음
      if (playerA.groups.isNotEmpty) {
        for (int j = i + 1; j < sortedPlayers.length; j++) {
          final playerB = sortedPlayers[j];
          if (playerA.groups.contains(playerB.id)) {
            pairsWithScore.add(
              MatchCandidate([
                playerA,
                playerB,
              ], _scorer.calculatePairScore(playerA, playerB)),
            );
          }
        }
        continue; // 그룹이 있는 플레이어는 아래의 일반 매칭 탐색을 건너뜀
      }

      for (
        int j = i + 1;
        j <
            min(
              i + 1 + MatchingConstants.pairSearchRange,
              sortedPlayers.length,
            );
        j++
      ) {
        final playerB = sortedPlayers[j];
        if (playerB.groups.isNotEmpty) continue; // B가 그룹이 있다면 일반 매칭 대상에서 제외

        pairsWithScore.add(
          MatchCandidate([
            playerA,
            playerB,
          ], _scorer.calculatePairScore(playerA, playerB)),
        );
      }
    }

    return pairsWithScore;
  }
}
