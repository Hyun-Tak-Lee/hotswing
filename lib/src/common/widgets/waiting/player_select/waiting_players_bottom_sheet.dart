import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/enums/widget_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/repository/shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/bottom_sheet_drag_handle.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/player_select_header.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/empty_waiting_player_view.dart';
import 'package:hotswing/src/common/widgets/waiting/player_select/waiting_player_card.dart';

/// 모바일 환경에서 코트 빈 슬롯에 대기 멤버를 배정하기 위한 바텀시트 위젯.
class WaitingPlayersBottomSheet extends StatefulWidget {
  /// 바텀시트 상단 타이틀 (예: '1 코트 멤버 추가').
  final String title;

  const WaitingPlayersBottomSheet({super.key, required this.title});

  /// 바텀시트를 표시하고 선택된 [Player]를 반환하는 정적 메서드.
  static Future<Player?> show({
    required BuildContext context,
    required String title,
  }) {
    return showModalBottomSheet<Player>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => WaitingPlayersBottomSheet(title: title),
    );
  }

  @override
  State<WaitingPlayersBottomSheet> createState() =>
      _WaitingPlayersBottomSheetState();
}

class _WaitingPlayersBottomSheetState extends State<WaitingPlayersBottomSheet> {
  SortCriterion _sortCriterion = SortCriterion.played;

  @override
  void initState() {
    super.initState();
    // 태블릿 대기 패널과 동일한 키값으로 정렬 순서를 불러와 공유
    SharedProvider().getString(PlayerConstants.waitingSortCriterionKey).then((
      val,
    ) {
      if (mounted && val != null) {
        setState(() {
          _sortCriterion = val == 'name'
              ? SortCriterion.name
              : SortCriterion.played;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final courtColors = context.courtColors;
    final playersProvider = context.watch<PlayersProvider>();
    final playerList = playersProvider.getSortedUnassignedPlayers(
      criterion: _sortCriterion,
      ascending: true,
    );
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final sheetHeight =
        MediaQuery.sizeOf(context).height * (isLandscape ? 0.85 : 0.52);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 16.0,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          const BottomSheetDragHandle(),
          PlayerSelectHeader(
            title: widget.title,
            count: playerList.length,
            sortCriterion: _sortCriterion,
            onSortChanged: _handleSortChanged,
          ),
          Divider(height: 1.0, color: courtColors.homeDivider),
          Expanded(
            child: playerList.isEmpty
                ? const EmptyWaitingPlayerView()
                : ListView.builder(
                    padding: EdgeInsets.only(
                      top: 8.0,
                      bottom: 8.0 + bottomInset,
                    ),
                    itemCount: playerList.length,
                    itemBuilder: (context, index) {
                      final player = playerList[index];
                      final groupInfo = playersProvider.getGroupInfo(player.id);
                      return WaitingPlayerCard(
                        player: player,
                        groupInfo: groupInfo,
                        onTap: () => Navigator.of(context).pop(player),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  void _handleSortChanged(SortCriterion criterion) {
    if (_sortCriterion != criterion) {
      setState(() {
        _sortCriterion = criterion;
      });
    }
    // 태블릿 대기 패널과 동일한 키값으로 저장하여 재접속 및 화면 간 동기화 유지
    SharedProvider().saveString(
      PlayerConstants.waitingSortCriterionKey,
      criterion.name,
    );
  }
}
