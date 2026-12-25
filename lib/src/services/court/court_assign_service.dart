import 'dart:math';
import 'package:hotswing/src/common/constants/matching_constants.dart';
import 'package:hotswing/src/models/options/option.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/services/court/matching/club_match_finder.dart';
import 'package:hotswing/src/services/court/matching/match_candidate.dart';
import 'package:hotswing/src/services/court/matching/match_score_calculator.dart';
import 'package:hotswing/src/services/court/matching/solo_match_finder.dart';
import 'package:realm/realm.dart';

/// 코트 배정 및 플레이어 매칭 알고리즘을 수행하는 서비스.
///
/// 점수 계산과 개인전/교류전 선수 선택은 `matching/` 하위 클래스에 위임합니다.
class CourtAssignService {
  final Options _options;
  final MatchScoreCalculator _scorer;
  final MatchCandidateSelector _selector;
  final SoloMatchFinder _soloMatchFinder;

  CourtAssignService._(
    this._options,
    this._scorer,
    this._selector,
    this._soloMatchFinder,
  );

  /// [Options] 설정을 기반으로 [CourtAssignService] 인스턴스를 생성합니다.
  ///
  /// [random]은 테스트에서 매칭 결과를 재현할 때만 주입합니다.
  factory CourtAssignService(Options options, {Random? random}) {
    final sharedRandom = random ?? Random();
    final scorer = MatchScoreCalculator(options);
    final selector = MatchCandidateSelector(options, sharedRandom);
    return CourtAssignService._(
      options,
      scorer,
      selector,
      SoloMatchFinder(scorer, selector, sharedRandom),
    );
  }

  /// 일반 경기에서 현재 코트 상태와 대기자 목록을 기반으로 추천 플레이어 목록을 반환합니다.
  ///
  /// 운영진 대기 옵션([Options.reserveManager])이 활성화되어 있는 경우,
  /// 배정 후 남은 활성 운영진이 없으면 후보 1명을 대기열에 남기도록 재매칭합니다.
  List<Player> getRecommendedPlayersForCourt({
    required List<Player> unassignedPlayers,
    required List<Player> currentPlayersOnCourt,
  }) {
    // 1. 비활성화 유저 필터링
    List<Player> activePlayers = unassignedPlayers
        .where((p) => p.activate)
        .toList();

    // 2. 우선 전체 활성 유저를 대상으로 매칭 시도
    List<Player> results = _soloMatchFinder.findPlayers(
      availablePlayers: activePlayers,
      currentPlayersOnCourt: currentPlayersOnCourt,
    );

    // 3. 매니저 예약(최소 1명 남기기) 옵션 처리
    if (_options.reserveManager) {
      final managers = activePlayers.where((p) => p.role == 'manager').toList();

      if (managers.isNotEmpty) {
        // 배정된 인원 중 매니저가 몇 명인지 세어봄으로써 남은 매니저 유무 확인
        int assignedManagersCount = results
            .where((p) => p.role == 'manager')
            .length;
        bool allManagersAssigned = assignedManagersCount == managers.length;

        // 남은 매니저가 없다면, 가장 대기하기 적합한 매니저 1명을 배제하고 재매칭
        if (allManagersAssigned) {
          final bestManagerCandidate = _selectBestManagerCandidate(managers);
          if (bestManagerCandidate != null) {
            final activePlayersWithoutManager = activePlayers
                .where((p) => p.id != bestManagerCandidate.id)
                .toList();
            results = _soloMatchFinder.findPlayers(
              availablePlayers: activePlayersWithoutManager,
              currentPlayersOnCourt: currentPlayersOnCourt,
            );
          }
        }
      }
    }

    return results;
  }

  /// 클럽전 경기에서 그룹 라벨을 기반으로 코트에 추천할 플레이어 목록을 반환합니다.
  List<Player> getRecommendedPlayersForClubMatch({
    required List<Player> unassignedPlayers,
    required List<Player> currentPlayersOnCourt,
    required Map<ObjectId, String> playerGroupLabels,
  }) {
    // 1. 비활성화 및 그룹이 없는 유저 필터링
    List<Player> activePlayers = unassignedPlayers
        .where((p) => p.activate && playerGroupLabels.containsKey(p.id))
        .toList();

    // 2. 전체 활성 유저를 대상으로 매칭 시도 및 결과 반환
    return ClubMatchFinder(_scorer, _selector, playerGroupLabels).findPlayers(
      availablePlayers: activePlayers,
      currentPlayersOnCourt: currentPlayersOnCourt,
    );
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  /// 매니저(대기자)로서 가장 적합한 플레이어 하나를 선정
  /// 플레이 횟수 및 대기 횟수 기준 적합자 선정
  Player? _selectBestManagerCandidate(List<Player> players) {
    if (players.isEmpty) return null;

    return players.reduce((a, b) {
      final scoreA =
          (a.played + a.lated) * 1.0 -
          (a.waited * MatchingConstants.managerReserveWaitedFactor);
      final scoreB =
          (b.played + b.lated) * 1.0 -
          (b.waited * MatchingConstants.managerReserveWaitedFactor);
      return scoreA > scoreB ? a : b;
    });
  }
}
