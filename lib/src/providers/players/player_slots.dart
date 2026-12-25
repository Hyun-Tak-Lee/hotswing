part of '../players_provider.dart';

/// 대기열 및 코트 슬롯 단위의 선수 배치, 제거, 이동을 담당하는 mixin.
mixin _PlayerSlots on _PlayersProviderBase {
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
}
