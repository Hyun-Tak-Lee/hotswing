part of '../players_provider.dart';

/// 추천 선수 자동 배정과 경기 종료 처리를 담당하는 mixin.
mixin _CourtMatching on _PlayersProviderBase, _PlayerGroups {
  /// 지정된 코트([sectionIndex])가 현재 경기 종료 처리 진행 중인지 여부를 반환합니다.
  bool isCourtFinishing(int sectionIndex) =>
      _finishingCourtIndices.contains(sectionIndex);

  /// 지정된 배정 코트([sectionIndex])의 경기를 종료하고 선수들을 대기열로 복귀시킵니다.
  ///
  /// 코트별 종료 처리 상태를 관리하여 연타 및 중복 처리를 방지합니다.
  Future<void> finishCourtMatch({required int sectionIndex}) async {
    if (sectionIndex < 0 || sectionIndex >= _assignedPlayers.length) {
      return;
    }

    if (_finishingCourtIndices.contains(sectionIndex)) {
      return;
    }

    if (!_assignedPlayers[sectionIndex].any((p) => p != null)) {
      return;
    }

    _finishingCourtIndices.add(sectionIndex);
    notifyListeners();

    try {
      final matchResult = _courtSlotService.finishCourtMatch(
        assignedCourts: _assignedPlayers,
        courtStartTimes: _courtStartTimes,
        courtIndex: sectionIndex,
      );

      if (matchResult != null) {
        _playerService.finishMatchBatch(
          unassignedPlayers: _unassignedPlayers,
          courtPlayers: matchResult.courtPlayers,
          elapsedSeconds: matchResult.elapsedSeconds,
        );
        _unassignedPlayers.addAll(matchResult.courtPlayers);
        _saveLoadedPlayers();
      }
    } finally {
      _finishingCourtIndices.remove(sectionIndex);
      notifyListeners();
    }
  }

  /// 코트의 경기를 종료하거나 비우고 선수들을 대기열로 복귀시킵니다.
  ///
  /// [played]가 1이면 경기 기록 및 플레이 시간을 누적 처리합니다.
  void movePlayersFromCourtToUnassigned({
    required int sectionIndex,
    required String targetCourtKind,
    int played = 1,
  }) {
    List<List<Player?>> targetCourtPlayers = targetCourtKind == "assigned"
        ? _assignedPlayers
        : _standbyPlayers;

    if (sectionIndex < 0 || sectionIndex >= targetCourtPlayers.length) {
      return;
    }
    List<Player?> playersInCourt = List.from(targetCourtPlayers[sectionIndex]);

    int elapsedSeconds = 0;
    if (targetCourtKind == "assigned" &&
        sectionIndex < _courtStartTimes.length) {
      final startTime = _courtStartTimes[sectionIndex];
      if (played == 1 && startTime != null) {
        elapsedSeconds = DateTime.now().difference(startTime).inSeconds;
      }
      _courtStartTimes[sectionIndex] = null;
    }

    for (int i = 0; i < playersInCourt.length; i++) {
      Player? player = playersInCourt[i];
      if (player != null) {
        if (played == 1) {
          _playerService.playedFinish(player, elapsedSeconds: elapsedSeconds);
          _playerService.addGamesPlayedWith(player, playersInCourt, played);
        }

        if (!_unassignedPlayers.contains(player)) {
          _unassignedPlayers.add(player);
        }
        targetCourtPlayers[sectionIndex][i] = null;
      }
    }
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [sectionIndex]번째 진행 코트에 배정된 선수 목록을 반환합니다.
  List<Player> getAssignedPlayersInCourt(int sectionIndex) {
    if (sectionIndex < 0 || sectionIndex >= _assignedPlayers.length) {
      return [];
    }
    return _assignedPlayers[sectionIndex]
        .where((p) => p != null)
        .cast<Player>()
        .toList();
  }

  /// [sectionIndex]번째 대기 코트에 배정된 선수 목록을 반환합니다.
  List<Player> getStandbyPlayersInCourt(int sectionIndex) {
    if (sectionIndex < 0 || sectionIndex >= _standbyPlayers.length) {
      return [];
    }
    return _standbyPlayers[sectionIndex]
        .where((p) => p != null)
        .cast<Player>()
        .toList();
  }

  /// 현재 코트의 선수 구성에 맞추어 추천할 대기 선수를 반환합니다.
  List<Player> getRecommendedPlayers(
    List<Player> currentPlayersOnCourt, {
    bool isClubMatch = false,
  }) {
    if (isClubMatch) {
      final Map<ObjectId, String> playerGroupLabels = {};
      for (final player in _players.values) {
        final info = getGroupInfo(player.id);
        if (info != null) {
          playerGroupLabels[player.id] = info.label;
        }
      }
      return _courtService.getRecommendedPlayersForClubMatch(
        unassignedPlayers: _unassignedPlayers,
        currentPlayersOnCourt: currentPlayersOnCourt,
        playerGroupLabels: playerGroupLabels,
      );
    }

    return _courtService.getRecommendedPlayersForCourt(
      unassignedPlayers: _unassignedPlayers,
      currentPlayersOnCourt: currentPlayersOnCourt,
    );
  }

  /// [sectionIndex]번째 진행 코트에 추천 선수를 자동으로 배정합니다.
  void assignNextPlayersToAssignedCourt(
    int sectionIndex, {
    bool isClubMatch = false,
  }) {
    List<Player> currentPlayers = getAssignedPlayersInCourt(sectionIndex);
    List<Player> recommendedPlayers = getRecommendedPlayers(
      currentPlayers,
      isClubMatch: isClubMatch,
    );
    addPlayersToAssignedCourt(sectionIndex, recommendedPlayers);
  }

  /// [sectionIndex]번째 대기 코트에 추천 선수를 자동으로 배정합니다.
  void assignNextPlayersToStandbyCourt(
    int sectionIndex, {
    bool isClubMatch = false,
  }) {
    List<Player> currentPlayers = getStandbyPlayersInCourt(sectionIndex);
    List<Player> recommendedPlayers = getRecommendedPlayers(
      currentPlayers,
      isClubMatch: isClubMatch,
    );
    addPlayersToStandbyCourt(sectionIndex, recommendedPlayers);
  }

  /// [sectionIndex]번째 진행 코트의 빈 슬롯에 [playersToAdd] 목록의 선수를 채웁니다.
  void addPlayersToAssignedCourt(int sectionIndex, List<Player> playersToAdd) {
    if (sectionIndex < 0 || sectionIndex >= _assignedPlayers.length) return;

    final previousCourts = _snapshotAssignedCourts();
    _courtSlotService.fillCourtSlots(
      court: _assignedPlayers[sectionIndex],
      unassignedPlayers: _unassignedPlayers,
      playersToAdd: playersToAdd,
    );

    _updateCourtStartTime(sectionIndex, previousCourts: previousCourts);
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [sectionIndex]번째 대기 코트의 빈 슬롯에 [playersToAdd] 목록의 선수를 채웁니다.
  void addPlayersToStandbyCourt(int sectionIndex, List<Player> playersToAdd) {
    if (sectionIndex < 0 || sectionIndex >= _standbyPlayers.length) return;

    _courtSlotService.fillCourtSlots(
      court: _standbyPlayers[sectionIndex],
      unassignedPlayers: _unassignedPlayers,
      playersToAdd: playersToAdd,
    );

    _ensureSpareStandbyCourt();
    _saveLoadedPlayers();
    notifyListeners();
  }
}
