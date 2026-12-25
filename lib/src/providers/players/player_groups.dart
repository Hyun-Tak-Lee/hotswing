part of '../players_provider.dart';

/// 동반 그룹의 표시 정보 및 사용자 지정 이름을 관리하는 mixin.
mixin _PlayerGroups on _PlayersProviderBase {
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
}
