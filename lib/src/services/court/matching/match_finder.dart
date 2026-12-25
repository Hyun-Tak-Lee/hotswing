import 'package:flutter/foundation.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_score_calculator.dart';

/// 3명이 있는 코트를 한 명의 파트너와 상대 팀 2명으로 나눈 결과.
typedef CourtTeamSplit = ({Player partner, List<Player> opponents});

/// 개인전과 교류전이 공유하는 코트 매칭 흐름.
///
/// 코트에 있는 인원수에 따른 배정 순서와 점수 합산은 이 클래스가 담당하고,
/// 누구와 짝을 지을 수 있는지에 대한 규칙은 하위 클래스가 정의합니다.
abstract class MatchFinder {
  /// 페어 및 팀 점수 계산기.
  @protected
  final MatchScoreCalculator scorer;

  final MatchCandidateSelector _selector;

  /// 점수 계산기와 후보 선택기를 받아 생성합니다.
  const MatchFinder(this.scorer, this._selector);

  /// 현재 코트 인원수에 따라 추가로 배정할 선수 목록을 반환합니다.
  List<Player> findPlayers({
    required List<Player> availablePlayers,
    required List<Player> currentPlayersOnCourt,
  }) {
    switch (currentPlayersOnCourt.length) {
      case 1:
        return _findForOnePlayer(
          availablePlayers: availablePlayers,
          playerOnCourt: currentPlayersOnCourt.first,
        );
      case 2:
        return findSecondPair(
          availablePlayers: availablePlayers,
          firstTeam: currentPlayersOnCourt,
        );
      case 3:
        final fourthPlayer = _findFourthPlayer(
          availablePlayers: availablePlayers,
          playersOnCourt: currentPlayersOnCourt,
        );
        return fourthPlayer != null ? [fourthPlayer] : [];
      default:
        return _findForEmptyCourt(availablePlayers);
    }
  }

  /// [candidate]가 [target]과 같은 팀이 될 수 있는지 확인합니다.
  @protected
  bool canPair(Player target, Player candidate);

  /// [players]에서 같은 팀이 될 수 있는 페어를 기본 점수와 함께 생성합니다.
  @protected
  List<MatchCandidate<List<Player>>> generateScoredPairs(List<Player> players);

  /// 3명이 있는 코트를 파트너와 상대 팀으로 나눕니다. 나눌 수 없으면 null을 반환합니다.
  @protected
  CourtTeamSplit? splitThreePlayers(List<Player> playersOnCourt);

  /// [firstTeam]과의 경기 이력 및 균형을 반영하여 상대 팀(페어)을 선정합니다.
  @protected
  List<Player> findSecondPair({
    required List<Player> availablePlayers,
    required List<Player> firstTeam,
  }) {
    final pairs = generateScoredPairs(availablePlayers);
    if (pairs.isEmpty) return [];

    scorer.applyTeamMatchModifiers(pairs, firstTeam);
    return _selector.selectTop<List<Player>>(pairs) ?? [];
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  /// 코트가 비어있을 때 두 팀을 차례로 선정합니다.
  List<Player> _findForEmptyCourt(List<Player> availablePlayers) {
    final firstTeam = _selector.selectTop<List<Player>>(
      generateScoredPairs(availablePlayers),
    );
    if (firstTeam == null) return [];

    return [
      ...firstTeam,
      ...findSecondPair(
        availablePlayers: _exclude(availablePlayers, firstTeam),
        firstTeam: firstTeam,
      ),
    ];
  }

  /// 1명이 코트에 있을 때 파트너를 먼저 정한 뒤 상대 팀을 선정합니다.
  List<Player> _findForOnePlayer({
    required List<Player> availablePlayers,
    required Player playerOnCourt,
  }) {
    final partner = _selector.selectTop<Player>([
      for (final candidate in availablePlayers)
        if (canPair(playerOnCourt, candidate))
          MatchCandidate(
            candidate,
            scorer.calculatePairScore(playerOnCourt, candidate),
          ),
    ]);
    if (partner == null) return [];

    return [
      partner,
      ...findSecondPair(
        availablePlayers: _exclude(availablePlayers, [partner]),
        firstTeam: [playerOnCourt, partner],
      ),
    ];
  }

  /// 3명이 코트에 있을 때 남은 한 자리에 가장 적합한 선수를 선정합니다.
  Player? _findFourthPlayer({
    required List<Player> availablePlayers,
    required List<Player> playersOnCourt,
  }) {
    if (availablePlayers.isEmpty) return null;

    final split = splitThreePlayers(playersOnCourt);
    if (split == null) return null;
    final (:partner, :opponents) = split;

    final candidates = <MatchCandidate<Player>>[];
    for (final candidate in availablePlayers) {
      if (!canPair(partner, candidate)) continue;

      final team = [partner, candidate];
      // 상대 팀 2명에 대한 중복 경기 페널티 및 성별/실력 조합 보너스 합산
      double score = scorer.calculatePairScore(partner, candidate);
      score += scorer.calculatePlayedWithPenalty(candidate, opponents);
      score += scorer.calculateTeamGenderBonus(opponents, team);
      score += scorer.calculateTeamRateBonus(opponents, team);
      candidates.add(MatchCandidate(candidate, score));
    }
    return _selector.selectTop<Player>(candidates);
  }

  List<Player> _exclude(List<Player> players, List<Player> excluded) {
    final excludedIds = excluded.map((p) => p.id).toSet();
    return players.where((p) => !excludedIds.contains(p.id)).toList();
  }
}
