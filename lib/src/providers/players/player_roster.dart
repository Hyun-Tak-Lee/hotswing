part of '../players_provider.dart';

/// 세션 참여 선수의 조회, 등록, 수정, 제외를 담당하는 mixin.
mixin _PlayerRoster on _PlayersProviderBase {
  /// [criterion] 기준 및 [ascending] 방향으로 정렬된 대기 선수 목록의 새 복사본을 반환합니다.
  List<Player> getSortedUnassignedPlayers({
    required SortCriterion criterion,
    required bool ascending,
  }) {
    return _playerService.sortWaitingPlayers(
      players: _unassignedPlayers,
      criterion: criterion,
      ascending: ascending,
    );
  }

  /// 전체 선수를 이름 가나다순으로 정렬하여 반환합니다. (캐싱 지원)
  List<Player> getPlayers() {
    if (_cachedSortedPlayers != null) {
      return _cachedSortedPlayers!;
    }
    var playerList = _players.values.toList();
    playerList.sort((a, b) {
      return a.name.compareTo(b.name);
    });
    _cachedSortedPlayers = List.unmodifiable(playerList);
    return _cachedSortedPlayers!;
  }

  /// 식별자([id])에 해당하는 선수를 반환합니다.
  Player? getPlayerById(ObjectId id) {
    return _players[id];
  }

  /// 이름 접두어([name])로 시작하는 선수 중 현재 세션에 참여하지 않은 선수를 최대 [count]명 검색합니다.
  ///
  /// 이미 참여 중인 선수를 다시 불러오면 통계가 초기화되고 대기열에 중복 등록되므로 검색 결과에서 제외합니다.
  List<Player> findPlayersByPrefix(String name, int count) {
    return _playerService
        .findPlayersByPrefix(name)
        .where((player) => !_players.containsKey(player.id))
        .take(count)
        .toList();
  }

  /// 신규 선수를 생성하여 DB 및 현재 세션에 추가합니다.
  void addPlayer({
    required String name,
    required String role,
    required int rate,
    required String grade,
    required String gender,
    required int played,
    required int waited,
    required int lated,
    required List<ObjectId> groups,
    required String description,
  }) {
    if (name.length > PlayerConstants.maxNameLength ||
        description.length > PlayerConstants.maxDescriptionLength) {
      return;
    }
    if (_players.values.any((player) => player.name == name)) return;

    final ObjectId newId = ObjectId();
    Player newPlayer = Player(
      newId,
      name,
      role,
      rate,
      grade,
      gender,
      played: played,
      waited: waited,
      lated: lated,
      gamesPlayedWith: {},
      groups: RealmList<ObjectId>(groups),
      recentMatchDate: DateTime.now(),
      description: description,
    );
    // DB 저장 실패 시 세션에만 존재하는 미관리 객체가 생기지 않도록 중단
    if (!_playerService.addPlayer(newPlayer)) return;
    addPlayerInCourt(newPlayer, groups);

    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 기존 선수를 세션에 불러오고 초기 통계를 설정합니다.
  void loadPlayer(Player player, List<ObjectId> groups, int lated) {
    addPlayerInCourt(player, groups);
    _playerService.resetStats(player, lated: lated);
    _playerService.updateGroups(player, groups);
    _playerService.updateRecentMatchDate(player);

    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [playerId] 선수의 프로필 정보와 동반 그룹 관계를 갱신합니다.
  void updatePlayer({
    required ObjectId playerId,
    required String newName,
    required int newRate,
    required String newGrade,
    required String newGender,
    required String newRole,
    required int newPlayed,
    required int newWaited,
    required int newLated,
    required List<ObjectId> newGroups,
    required String newDescription,
  }) {
    if (newName.length > PlayerConstants.maxNameLength ||
        newDescription.length > PlayerConstants.maxDescriptionLength) {
      return;
    }
    if (!_players.containsKey(playerId)) return;
    Player playerToUpdate = _players[playerId]!;

    // 1. 그룹 구성원 변경 여부 확인 (그룹 변경이 없으면 불필요한 해제를 건너뛰어 관계 보존)
    final oldGroups = List<ObjectId>.from(playerToUpdate.groups);
    final bool isGroupChanged =
        oldGroups.length != newGroups.length ||
        !oldGroups.every(newGroups.contains);

    if (isGroupChanged) {
      if (oldGroups.isNotEmpty) {
        // 새 그룹에서 제외된 기존 멤버들의 그룹 초기화
        for (final oldMemberId in oldGroups) {
          if (!newGroups.contains(oldMemberId)) {
            final Player? oldMember = _players[oldMemberId];
            if (oldMember != null) {
              _playerService.clearPlayerGroup(oldMember);
            }
          }
        }

        // 기존 그룹원들과의 상호 그룹 연결 해제
        _playerService.removeGroupPlayers(_players, oldGroups, playerId);
      }
    }

    // 2. 선수 기본 프로필 정보 업데이트
    _playerService.updatePlayer(
      playerToUpdate,
      newName,
      newRole,
      newRate,
      newGrade,
      newGender,
      newPlayed,
      newWaited,
      newLated,
      playerToUpdate.playTime,
      isGroupChanged ? newGroups : oldGroups,
      null,
      newDescription,
    );

    // 3. 새 그룹원들과의 상호 그룹 연결 갱신 (그룹이 변경된 경우에만 실행)
    if (isGroupChanged && newGroups.isNotEmpty) {
      _playerService.updateGroupPlayers(_players, newGroups, playerId);
    }

    // 4. 캐시 무효화 및 세션 저장
    _cachedGroupInfo = null;
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 세션에서 [playerId] 선수를 제거하고 코트 및 대기열에서도 제외합니다.
  void removePlayer(ObjectId playerId) {
    if (_players.containsKey(playerId)) {
      Player? playerToRemove = _players[playerId];
      if (playerToRemove == null) return;
      if (playerToRemove.groups.isNotEmpty) {
        _playerService.removeGroupPlayers(
          _players,
          playerToRemove.groups,
          playerId,
        );
      }
      final previousCourts = _snapshotAssignedCourts();
      for (
        int courtIndex = 0;
        courtIndex < _assignedPlayers.length;
        courtIndex++
      ) {
        final court = _assignedPlayers[courtIndex];
        if (!court.contains(playerToRemove)) continue;
        for (int i = 0; i < court.length; i++) {
          if (court[i] == playerToRemove) {
            court[i] = null;
          }
        }
        _updateCourtStartTime(courtIndex, previousCourts: previousCourts);
      }
      for (var court in _standbyPlayers) {
        for (int i = 0; i < court.length; i++) {
          if (court[i] == playerToRemove) {
            court[i] = null;
          }
        }
      }
      _unassignedPlayers.remove(playerToRemove);
      _players.remove(playerId);
      _saveLoadedPlayers();
      notifyListeners();
    }
  }

  /// 세션의 모든 플레이어와 코트 배치를 초기화합니다.
  void clearPlayers() {
    _players.clear();
    _unassignedPlayers.clear();
    for (int i = 0; i < _assignedPlayers.length; i++) {
      _assignedPlayers[i] = List.filled(CourtConstants.capacity, null);
    }
    _courtStartTimes.fillRange(0, _courtStartTimes.length, null);
    _standbyPlayers.clear();
    _ensureSpareStandbyCourt();
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [player]의 출석 활성화 상태를 토글합니다.
  void toggleIsActivate(Player player) {
    _playerService.updateActivate(player, !player.activate);
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 세션 내 모든 플레이어의 경기 및 대기 통계를 초기화합니다.
  void resetPlayerStats() {
    for (Player player in _players.values) {
      _playerService.resetStats(player);
    }
    notifyListeners();
  }

  /// 선수를 세션 및 대기열에 등록하고 동반 그룹을 설정합니다.
  void addPlayerInCourt(Player player, List<ObjectId> groups) {
    if (!_players.containsKey(player.id)) {
      _players[player.id] = player;
    }
    if (!_unassignedPlayers.contains(player)) {
      _unassignedPlayers.add(player);
    }
    if (player.groups.isNotEmpty) {
      _playerService.removeGroupPlayers(_players, player.groups, player.id);
    }
    if (groups.isNotEmpty) {
      _playerService.updateGroupPlayers(_players, groups, player.id);
    }
  }
}
