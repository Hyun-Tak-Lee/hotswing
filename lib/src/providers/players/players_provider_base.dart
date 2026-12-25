part of '../players_provider.dart';

/// [PlayersProvider]의 기능별 mixin이 공유하는 세션 상태와 저장·갱신 헬퍼.
abstract class _PlayersProviderBase with ChangeNotifier {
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

  @override
  void notifyListeners() {
    _cachedGroupInfo = null;
    _cachedSortedPlayers = null;
    super.notifyListeners();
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
