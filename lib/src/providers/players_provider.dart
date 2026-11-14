import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/constants/court_constants.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/models/options/option.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/models/ui/group_info.dart';
import 'package:hotswing/src/models/ui/player_drag_data.dart';
import 'package:hotswing/src/repository/realms/options.dart';
import 'package:hotswing/src/services/court/court_assign_service.dart';
import 'package:hotswing/src/services/court/court_slot_service.dart';
import 'package:hotswing/src/services/player/player_service.dart';
import 'package:hotswing/src/services/player/player_session_service.dart';
import 'package:realm/realm.dart';

/// 코트 배정, 대기열, 동반 그룹, 세션 영속화 등 경기 운영 전반의 상태를 관리하는 프로바이더.
class PlayersProvider with ChangeNotifier {
  late final CourtAssignService _courtService;
  final CourtSlotService _courtSlotService = const CourtSlotService();
  final PlayerSessionService _sessionService = PlayerSessionService();
  final PlayerService _playerService = PlayerService();

  late final Options _options;

  final Map<ObjectId, Player> _players = {};
  final List<List<Player?>> _assignedPlayers = [];
  final List<List<Player?>> _standbyPlayers = [];
  final List<Player> _unassignedPlayers = [];
  final List<DateTime?> _courtStartTimes = [];
  Map<ObjectId, GroupInfo>? _cachedGroupInfo;
  List<Player>? _cachedSortedPlayers;
  final Map<String, String> _customGroupNames = {};
  final Set<int> _finishingCourtIndices = {};
  late final AppLifecycleListener _lifecycleListener;

  /// [PlayersProvider] 생성자. 옵션 조회 및 서비스 초기화를 진행합니다.
  PlayersProvider() {
    _options = OptionsRepository.instance.getOptions();
    _courtService = CourtAssignService(_options);
    _lifecycleListener = AppLifecycleListener(
      onHide: _flushPendingSave,
      onPause: _flushPendingSave,
      onDetach: _flushPendingSave,
    );
    _ensureSpareStandbyCourt();
    initialized();
  }

  /// 진행 코트 또는 대기 코트에 1명 이상의 선수가 배정되어 있는지 여부.
  bool get hasActivePlayers {
    for (var court in _assignedPlayers) {
      if (court.any((p) => p != null)) return true;
    }
    for (var court in _standbyPlayers) {
      if (court.any((p) => p != null)) return true;
    }
    return false;
  }

  /// 현재 세션에 등록된 전체 선수 맵(읽기 전용).
  Map<ObjectId, Player> get players => Map.unmodifiable(_players);

  /// 대기열에 있는 미배정 선수 목록(읽기 전용).
  List<Player> get unassignedPlayers => List.unmodifiable(_unassignedPlayers);

  /// 진행 코트별 배치된 선수 목록(읽기 전용 2차원 리스트).
  List<List<Player?>> get assignedPlayers =>
      List.unmodifiable(_assignedPlayers);

  /// 대기 코트별 배치된 선수 목록(읽기 전용 2차원 리스트).
  List<List<Player?>> get standbyPlayers => List.unmodifiable(_standbyPlayers);

  /// 선수가 배정된 마지막 진행 코트의 번호(1부터 시작). 진행 코트가 모두 비어 있으면 0.
  ///
  /// 진행 코트 수를 이 값 미만으로 줄이면 배정된 선수가 코트에서 밀려나므로, 코트 수 설정의 하한으로 사용합니다.
  int get lastOccupiedAssignedCourtNumber =>
      _courtSlotService.lastOccupiedCourtNumber(_assignedPlayers);

  /// 코트별 경기 시작 시각 목록(읽기 전용).
  List<DateTime?> get courtStartTimes => List.unmodifiable(_courtStartTimes);

  @override
  void notifyListeners() {
    _cachedGroupInfo = null;
    _cachedSortedPlayers = null;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _sessionService.dispose(onFlush: _flushSave);
    super.dispose();
  }

  /// 로컬 저장소로부터 세션 상태 및 플레이어 데이터를 불러와 초기화합니다.
  Future<void> initialized() async {
    try {
      await _loadCustomGroupNames();
      await _loadInitialPlayers();
      await _loadInitialAssignedPlayersCount();

      final activePlayerIds = _players.keys.toList();
      _playerService.cleanupInactivePlayers(
        _options.inactiveDaysThreshold,
        activePlayerIds,
      );
      _playerService.cleanupGuestPlayers(activePlayerIds);

      _saveLoadedPlayers();
    } finally {
      notifyListeners();
    }
  }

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

  /// 진행 코트의 개수를 [newCount]로 변경합니다.
  void updateAssignedPlayersListCount(int newCount) {
    _courtSlotService.resizeAssignedCourts(
      assignedPlayers: _assignedPlayers,
      courtStartTimes: _courtStartTimes,
      unassignedPlayers: _unassignedPlayers,
      newCount: newCount,
    );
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

  /// 미배정 대기열에 [player]를 추가합니다.
  void addUnassignedPlayer(Player? player) {
    if (player == null) return;
    if (_unassignedPlayers.contains(player)) return;

    _unassignedPlayers.add(player);
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 미배정 대기열에서 [player]를 제거합니다.
  void removeUnassignedPlayer(Player player) {
    if (!_unassignedPlayers.remove(player)) return;

    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 진행 코트의 특정 슬롯에 [player]를 배치합니다.
  void addAssignedPlayer(Player? player, int courtIndex, int playerIndex) {
    final previousCourts = _snapshotAssignedCourts();
    if (!_courtSlotService.setPlayerAt(
      _assignedPlayers,
      courtIndex,
      playerIndex,
      player,
    )) {
      return;
    }
    _updateCourtStartTime(courtIndex, previousCourts: previousCourts);
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 진행 코트의 특정 슬롯에서 선수를 제거하고 반환합니다.
  Player? removeAssignedPlayer(int courtIndex, int playerIndex) {
    final previousCourts = _snapshotAssignedCourts();
    final removed = _courtSlotService.removePlayerAt(
      _assignedPlayers,
      courtIndex,
      playerIndex,
    );
    if (removed == null) return null;

    _updateCourtStartTime(courtIndex, previousCourts: previousCourts);
    _saveLoadedPlayers();
    notifyListeners();
    return removed;
  }

  /// 대기 코트의 특정 슬롯에 [player]를 배치합니다.
  void addStandbyPlayer(Player? player, int courtIndex, int playerIndex) {
    if (!_courtSlotService.setPlayerAt(
      _standbyPlayers,
      courtIndex,
      playerIndex,
      player,
    )) {
      return;
    }
    _ensureSpareStandbyCourt();
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 대기 코트의 특정 슬롯에서 선수를 제거하고 반환합니다.
  Player? removeStandbyPlayer(int courtIndex, int playerIndex) {
    final removed = _courtSlotService.removePlayerAt(
      _standbyPlayers,
      courtIndex,
      playerIndex,
    );
    if (removed == null) return null;

    _saveLoadedPlayers();
    notifyListeners();
    return removed;
  }

  /// 드래그 앤 드롭 [data]를 바탕으로 선수를 이동 또는 맞교환(스왑)하고, 변경 사항을 1회 알림([notifyListeners])으로 일괄 반영합니다.
  void moveOrSwapPlayer({
    required PlayerDragData data,
    required String targetSectionKind,
    required int targetSectionIndex,
    required int targetSubIndex,
  }) {
    final previousCourts = _snapshotAssignedCourts();
    final affectedCourts = _courtSlotService.moveOrSwapPlayer(
      assignedPlayers: _assignedPlayers,
      standbyPlayers: _standbyPlayers,
      unassignedPlayers: _unassignedPlayers,
      data: data,
      targetSectionKind: targetSectionKind,
      targetSectionIndex: targetSectionIndex,
      targetSubIndex: targetSubIndex,
    );

    for (final courtIndex in affectedCourts) {
      _updateCourtStartTime(courtIndex, previousCourts: previousCourts);
    }

    _ensureSpareStandbyCourt();
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 미배정 대기열의 [player]를 [targetSectionKind] 코트의 지정된 슬롯에 배치합니다.
  void assignUnassignedPlayer({
    required Player player,
    required String targetSectionKind,
    required int targetSectionIndex,
    required int targetSubIndex,
  }) {
    moveOrSwapPlayer(
      data: PlayerDragData(
        player: player,
        sourceSectionId: 'unassigned_${player.id}',
        sectionKind: PlayerSectionKind.unassigned.value,
        sectionIndex: -1,
        subIndex: -1,
      ),
      targetSectionKind: targetSectionKind,
      targetSectionIndex: targetSectionIndex,
      targetSubIndex: targetSubIndex,
    );
  }

  /// 새로운 대기 코트를 1개 추가합니다.
  void addStandByPlayers() {
    _standbyPlayers.add(List.filled(CourtConstants.capacity, null));
    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [court] 대기 코트를 삭제하고, 포함되어 있던 선수들을 미배정 대기열로 복구합니다.
  void removeStandByPlayers(List<Player?> court) {
    if (!_standbyPlayers.remove(court)) return;
    _unassignedPlayers.addAll(court.whereType<Player>());

    _saveLoadedPlayers();
    notifyListeners();
  }

  /// [standbyIndex]번째 대기 팀을 [assignedIndex]번째 진행 코트로 승격합니다.
  bool popStandByPlayerByIndex(int assignedIndex, int standbyIndex) {
    final previousCourts = _snapshotAssignedCourts();
    final success = _courtSlotService.popStandbyTeam(
      assignedPlayers: _assignedPlayers,
      standbyPlayers: _standbyPlayers,
      assignedIndex: assignedIndex,
      standbyIndex: standbyIndex,
    );
    if (!success) return false;

    _ensureSpareStandbyCourt();
    _updateCourtStartTime(assignedIndex, previousCourts: previousCourts);
    _saveLoadedPlayers();
    notifyListeners();
    return true;
  }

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

  /// 두 진행 코트([indexA], [indexB])의 선수 배치와 시작 시각을 맞교환합니다.
  void swapAssignedCourts(int indexA, int indexB) {
    if (!_courtSlotService.swapCourts(_assignedPlayers, indexA, indexB)) return;

    DateTime? tempTime = _courtStartTimes[indexA];
    _courtStartTimes[indexA] = _courtStartTimes[indexB];
    _courtStartTimes[indexB] = tempTime;

    _saveLoadedPlayers();
    notifyListeners();
  }

  /// 두 대기 코트([indexA], [indexB])의 선수 배치를 맞교환합니다.
  void swapStandbyCourts(int indexA, int indexB) {
    if (!_courtSlotService.swapCourts(_standbyPlayers, indexA, indexB)) return;

    _saveLoadedPlayers();
    notifyListeners();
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

  /// [playerId] 선수가 속한 동반 그룹의 정보([GroupInfo])를 반환합니다.
  GroupInfo? getGroupInfo(ObjectId playerId) {
    _cachedGroupInfo ??= _playerService.calculateGroupInfo(
      players: _players,
      customGroupNames: _customGroupNames,
      onObsoleteNamesFound: _saveLoadedPlayers,
    );
    return _cachedGroupInfo![playerId];
  }

  /// [memberIds] 그룹이 아닌 다른 그룹이 [name]을 표시 이름으로 사용 중인지 여부를 반환합니다.
  ///
  /// 사용자 지정 이름뿐 아니라 자동 부여된 기본 라벨("A", "B"...)도 비교 대상입니다.
  bool isGroupNameTaken(List<ObjectId> memberIds, String name) {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) return false;

    final memberIdSet = memberIds.toSet();
    return _players.keys.any(
      (id) =>
          !memberIdSet.contains(id) && getGroupInfo(id)?.label == trimmedName,
    );
  }

  /// [memberIds] 그룹 멤버들에 대한 사용자 지정 그룹 이름을 설정합니다. (빈 이름은 기본 라벨로 복원)
  ///
  /// 다른 그룹이 이미 사용 중인 이름이면 변경하지 않고 `false`를 반환합니다.
  bool updateGroupName(List<ObjectId> memberIds, String newName) {
    if (memberIds.isEmpty) return false;

    final String trimmedName = newName.trim();
    if (isGroupNameTaken(memberIds, trimmedName)) return false;

    final String groupKey = _playerService.generateGroupKey(memberIds);

    if (trimmedName.isEmpty) {
      _customGroupNames.remove(groupKey);
    } else {
      _customGroupNames[groupKey] = trimmedName;
    }

    _cachedGroupInfo = null;
    _saveLoadedPlayers();
    notifyListeners();
    return true;
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  Future<void> _loadInitialPlayers() async {
    final playerIds = await _sessionService.loadPlayerIds();
    if (playerIds.isNotEmpty) {
      _players.clear();
      final loadedPlayers = _playerService
          .findPlayersByIds(playerIds)
          .whereType<Player>();
      _players.addEntries(loadedPlayers.map((p) => MapEntry(p.id, p)));
    }

    final unassignedIds = await _sessionService.loadUnassignedPlayerIds();
    if (unassignedIds.isNotEmpty) {
      _unassignedPlayers.clear();
      _unassignedPlayers.addAll(
        _playerService.findPlayersByIds(unassignedIds).whereType<Player>(),
      );
    }

    final assignedIds = await _sessionService.loadAssignedPlayerIds();
    if (assignedIds.isNotEmpty) {
      _assignedPlayers.clear();
      _assignedPlayers.addAll(
        assignedIds.map((ids) => _playerService.findPlayersByIds(ids)),
      );
    }

    final standbyIds = await _sessionService.loadStandbyPlayerIds();
    if (standbyIds.isNotEmpty) {
      _standbyPlayers.clear();
      _standbyPlayers.addAll(
        standbyIds.map((ids) => _playerService.findPlayersByIds(ids)),
      );
    }
    _ensureSpareStandbyCourt();

    final startTimes = await _sessionService.loadCourtStartTimes();
    _courtStartTimes.clear();
    if (startTimes.isNotEmpty) {
      _courtStartTimes.addAll(startTimes);
    } else {
      _courtStartTimes.addAll(List.filled(_assignedPlayers.length, null));
    }
  }

  Future<void> _loadInitialAssignedPlayersCount() async {
    final int initialCount = _options.numberOfSections;
    updateAssignedPlayersListCount(initialCount);
  }

  void _saveLoadedPlayers() {
    _sessionService.scheduleSave(_flushSave);
  }

  Future<void> _flushSave() {
    return _sessionService.saveSession(
      players: _players,
      unassignedPlayers: _unassignedPlayers,
      assignedPlayers: _assignedPlayers,
      standbyPlayers: _standbyPlayers,
      courtStartTimes: _courtStartTimes,
      customGroupNames: _customGroupNames,
    );
  }

  void _flushPendingSave() {
    _sessionService.flushPendingSave(_flushSave);
  }

  Future<void> _loadCustomGroupNames() async {
    final loadedNames = await _sessionService.loadCustomGroupNames();
    _customGroupNames.clear();
    _customGroupNames.addAll(loadedNames);
  }

  List<List<Player?>> _snapshotAssignedCourts() {
    return _assignedPlayers.map(List<Player?>.of).toList();
  }

  void _updateCourtStartTime(
    int courtIndex, {
    required List<List<Player?>> previousCourts,
  }) {
    if (courtIndex < 0 || courtIndex >= _assignedPlayers.length) return;
    _courtStartTimes[courtIndex] = _courtSlotService.calculateCourtStartTime(
      courtPlayers: _assignedPlayers[courtIndex],
      previousPlayers: courtIndex < previousCourts.length
          ? previousCourts[courtIndex]
          : const [],
      currentStartTime: _courtStartTimes[courtIndex],
    );
  }

  bool _ensureSpareStandbyCourt() {
    return _courtSlotService.ensureSpareStandbyCourt(_standbyPlayers);
  }
}
