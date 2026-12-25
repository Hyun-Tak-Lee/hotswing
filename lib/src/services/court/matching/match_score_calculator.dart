import 'dart:math';
import 'package:hotswing/src/common/constants/matching_constants.dart';
import 'package:hotswing/src/models/options/option.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';

/// 페어 및 팀 간 매칭 적합도 점수를 계산하는 클래스.
class MatchScoreCalculator {
  final Options _options;

  /// 가중치 설정([Options])을 받아 생성합니다.
  const MatchScoreCalculator(this._options);

  /// 두 플레이어 간의 매칭 점수를 계산합니다. (점수가 높을수록 매칭 적합도가 높음)
  double calculatePairScore(Player player1, Player player2) {
    // 두 사람이 같은 그룹인지 확인
    final bool isGroupMember = player1.groups.contains(player2.id);

    // 실력 점수: 레이팅 차이가 적을수록 높은 점수 부여
    final double rateDiff = isGroupMember
        ? 0.0
        : (player1.rate - player2.rate).abs().toDouble();
    final skillScore = 1.0 - (rateDiff / MatchingConstants.pairRateDiffScale);

    // 성별 점수: 같은 성별일 경우 가산점을 부여하여 동성 페어 우선 결성 추구
    final genderScore = (isGroupMember || player1.gender == player2.gender)
        ? MatchingConstants.sameGenderPairBonus
        : 0.0;

    // 대기 점수: 대기 시간이 길수록 높은 점수 부여
    final totalWaited = player1.waited + player2.waited;
    final waitedScore = totalWaited * MatchingConstants.waitedScorePerTurn;

    // 플레이 점수: 경기 횟수가 많을수록 감점 처리
    final totalPlayed =
        player1.played + player1.lated + player2.played + player2.lated;
    final playedScore =
        totalPlayed * -MatchingConstants.playedPenaltyPerGame; // 음수화하여 감점 처리

    // 중복 플레이 점수: 이미 매칭되었던 페어일 경우 감점 처리
    final gamesPlayedTogether =
        player1.gamesPlayedWith[player2.id.hexString] ?? 0;
    final playedWithScore =
        1.0 - (gamesPlayedTogether * MatchingConstants.pairPlayedWithPenalty);

    // 각 항목에 설정된 가중치를 곱하여 최종 점수 산출
    return skillScore +
        genderScore +
        (waitedScore * _options.waitedWeight) +
        (playedScore * _options.playedWeight) +
        playedWithScore;
  }

  /// 상대 팀(첫 번째 팀)과의 매칭 페널티 및 성별, 실력 보너스를 두 번째 팀 후보군에 적용
  void applyTeamMatchModifiers(
    List<MatchCandidate<List<Player>>> pairsWithScore,
    List<Player> firstTeamPlayers,
  ) {
    for (var entry in pairsWithScore) {
      final playerA = entry.item[0];
      final playerB = entry.item[1];

      double teamModifier = 0.0;
      // 1. 중복 플레이 기반 페널티
      teamModifier += calculatePlayedWithPenalty(playerA, firstTeamPlayers);
      teamModifier += calculatePlayedWithPenalty(playerB, firstTeamPlayers);

      // 2. 팀 대 팀 성별 구성 비교 보너스 (앞 팀 구성과 뒷 팀 구성이 일치할수록 가중)
      teamModifier += calculateTeamGenderBonus(firstTeamPlayers, [
        playerA,
        playerB,
      ]);

      // 3. 팀 간 실력(Rate) 차이에 따른 미세 조정 (평균 레이팅이 비슷할수록 소폭 가산점 부여)
      teamModifier += calculateTeamRateBonus(firstTeamPlayers, [
        playerA,
        playerB,
      ]);

      entry.score += teamModifier;
    }
  }

  /// 상대팀(opponents)과의 중복 플레이 경험에 따른 페널티 계산
  double calculatePlayedWithPenalty(Player candidate, List<Player> opponents) {
    double penalty = 0.0;

    for (var opponent in opponents) {
      final gamesPlayed = candidate.gamesPlayedWith[opponent.id.hexString] ?? 0;
      penalty -=
          gamesPlayed *
          MatchingConstants.opponentPlayedWithPenalty *
          _options.playedWithWeight;
    }

    return penalty;
  }

  /// 코트 전체의 성별 구성에 따른 매칭 점수 보너스
  ///
  /// 1. 1팀(앞 팀)이 혼복인 경우:
  ///    - 2팀도 혼복일 때 최고 보너스([MatchingConstants.mixedDoublesCourtBonus])를 부여해 2:2 혼복 코트를 우선 구성
  ///    - 혼복 vs 동성의 불균형 매칭에는 보너스 없음
  ///
  /// 2. 1팀이 동성(남남/여여)인 경우:
  ///    - 2팀 구성 시 'genderWeight' 값에 따라 선호하는 코트 양상을 반영:
  ///      * 가중치 2.0(단식 코트 선호): 1팀과 똑같은 동성을 2팀으로 선호 (남남 vs 남남)
  ///      * 가중치 0.0(혼성 코트 선호): 1팀과 반대되는 동성을 2팀으로 선호 (남남 vs 여여)
  double calculateTeamGenderBonus(List<Player> teamA, List<Player> teamB) {
    if (teamA.length < 2 || teamB.length < 2) return 0.0;

    bool isTeamAMixed = teamA[0].gender != teamA[1].gender;
    bool isTeamBMixed = teamB[0].gender != teamB[1].gender;

    // 1. 1팀이 혼복인 경우
    if (isTeamAMixed) {
      // 2팀 또한 혼복일 시 고정 만점을 부여하여 최우선 매칭 (동성 페어 가산점 차 극복)
      // 동성일 경우 밸런스 붕괴를 막기 위해 아주 큰 패널티 부여
      return isTeamBMixed
          ? MatchingConstants.mixedDoublesCourtBonus
          : -MatchingConstants.unbalancedGenderCourtPenalty;
    }

    // 2. 1팀이 동성인 경우
    // 2-1. 동성 vs 혼복 구도는 피함 (밸런스 붕괴 패널티 부여)
    if (isTeamBMixed) return -MatchingConstants.unbalancedGenderCourtPenalty;

    // 2-2. 1팀과 2팀이 같은 동성인지 확인 (예: 남남 vs 남남)
    bool isSameGenderAcrossTeams = teamA[0].gender == teamB[0].gender;

    // genderWeight (0.0 ~ 2.0) -> (-1.0 ~ 1.0 비율)
    double weightRatio = _options.genderWeight - 1.0;

    // 양 팀의 구성(남남/여여)이 일치할 시엔 그대로 배율 적용, 반대 구성이면 음수로 반전
    return (isSameGenderAcrossTeams ? weightRatio : -weightRatio) *
        MatchingConstants.sameGenderCourtMaxBonus;
  }

  /// 팀 간 평균 레이팅의 차이가 적을수록 보너스를 주며, 차이가 클수록 기하급수적으로 큰 감점(패널티)을 부여
  double calculateTeamRateBonus(List<Player> teamA, List<Player> teamB) {
    if (teamA.isEmpty || teamB.isEmpty) return 0.0;

    final teamARateAvg =
        teamA.fold(0.0, (sum, p) => sum + p.rate) / teamA.length;
    final teamBRateAvg =
        teamB.fold(0.0, (sum, p) => sum + p.rate) / teamB.length;
    final teamRateDiff = (teamARateAvg - teamBRateAvg).abs();

    // 차이가 0일 때 감점이 없는 최고점(0점)입니다.
    // 차이가 커질수록 제곱(square)에 비례하여 마이너스(감점)가 가파르게 커집니다.
    return pow(teamRateDiff / MatchingConstants.teamRateDiffScale, 2) *
        -1 *
        _options.skillWeight;
  }
}
