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

part 'players/court_management.dart';
part 'players/court_matching.dart';
part 'players/player_groups.dart';
part 'players/player_roster.dart';
part 'players/player_slots.dart';
part 'players/players_provider_base.dart';

/// 코트 배정, 대기열, 동반 그룹, 세션 영속화 등 경기 운영 전반의 상태를 관리하는 프로바이더.
///
/// 기능별 구현은 `players/` 하위 mixin 파일에 나뉘어 있습니다.
class PlayersProvider extends _PlayersProviderBase
    with
        _PlayerRoster,
        _PlayerSlots,
        _PlayerGroups,
        _CourtManagement,
        _CourtMatching {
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

  Future<void> _loadCustomGroupNames() async {
    final loadedNames = await _sessionService.loadCustomGroupNames();
    _customGroupNames.clear();
    _customGroupNames.addAll(loadedNames);
  }
}
