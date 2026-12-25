import 'dart:math';
import 'package:hotswing/src/common/constants/court_constants.dart';
import 'package:hotswing/src/common/constants/matching_constants.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_finder.dart';

/// 개인전 규칙으로 코트에 배정할 선수를 선택하는 클래스.
///
/// 그룹이 지정된 선수는 그룹 멤버끼리만, 나머지는 실력이 인접한 선수끼리 짝을 짓습니다.
class SoloMatchFinder extends MatchFinder {
  final Random _random;

  /// 점수 계산기, 후보 선택기, 난수 생성기를 받아 생성합니다.
  const SoloMatchFinder(super.scorer, super.selector, this._random);

  @override
  List<Player> findPlayers({
    required List<Player> availablePlayers,
    required List<Player> currentPlayersOnCourt,
  }) {
    // 전원이 코트에 들어갈 수 있으면 매칭 없이 모두 배정
    if (availablePlayers.length + currentPlayersOnCourt.length <=
        CourtConstants.capacity) {
      return availablePlayers.toList();
    }
    return super.findPlayers(
      availablePlayers: availablePlayers,
      currentPlayersOnCourt: currentPlayersOnCourt,
    );
  }

  @override
  bool canPair(Player target, Player candidate) {
    if (target.groups.isNotEmpty) {
      return target.groups.contains(candidate.id);
    }
    return candidate.groups.isEmpty;
  }

  @override
  List<Player> findSecondPair({
    required List<Player> availablePlayers,
    required List<Player> firstTeam,
  }) {
    if (availablePlayers.length < 2) return availablePlayers;
    return super.findSecondPair(
      availablePlayers: availablePlayers,
      firstTeam: firstTeam,
    );
  }

  /// 점수가 가장 높은 2명을 상대 팀으로 가정하고 남은 1명을 파트너로 설정합니다.
  @override
  CourtTeamSplit? splitThreePlayers(List<Player> playersOnCourt) {
    List<Player> opponents = const [];
    double bestScore = -double.infinity;

    for (int i = 0; i < playersOnCourt.length; i++) {
      for (int j = i + 1; j < playersOnCourt.length; j++) {
        final score = scorer.calculatePairScore(
          playersOnCourt[i],
          playersOnCourt[j],
        );
        if (score > bestScore) {
          bestScore = score;
          opponents = [playersOnCourt[i], playersOnCourt[j]];
        }
      }
    }

    final opponentIds = opponents.map((p) => p.id).toSet();
    return (
      partner: playersOnCourt.firstWhere((p) => !opponentIds.contains(p.id)),
      opponents: opponents,
    );
  }

  /// 플레이어 리스트에서 가능한 모든 인접 조합을 생성하고 기본 점수를 매깁니다.
  @override
  List<MatchCandidate<List<Player>>> generateScoredPairs(List<Player> players) {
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
              ], scorer.calculatePairScore(playerA, playerB)),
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
          ], scorer.calculatePairScore(playerA, playerB)),
        );
      }
    }

    return pairsWithScore;
  }
}
