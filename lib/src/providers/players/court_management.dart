part of '../players_provider.dart';

/// 진행/대기 코트의 개수 변경, 추가, 삭제, 승격, 교환을 담당하는 mixin.
mixin _CourtManagement on _PlayersProviderBase {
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
}
