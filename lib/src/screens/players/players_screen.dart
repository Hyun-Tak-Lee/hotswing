import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/screens/players/view_models/players_view_model.dart';
import 'package:hotswing/src/screens/players/widgets/players_filter/players_filter_bottom_sheet.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/common/widgets/dialogs/confirmation_dialog.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/screens/players/widgets/player_list/player_list_entry.dart';
import 'package:hotswing/src/screens/players/widgets/players_screen_header.dart';

/// 전체 등록된 멤버 목록 조회, 검색, 필터링, 수정 및 일괄 삭제 기능을 제공하는 화면 위젯.
class PlayersScreen extends StatelessWidget {
  /// [PlayersScreen] 생성자.
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PlayersViewModel(context.read<PlayersProvider>()),
      child: const _PlayersScreenContent(),
    );
  }
}

class _PlayersScreenContent extends StatefulWidget {
  const _PlayersScreenContent();

  @override
  State<_PlayersScreenContent> createState() => _PlayersScreenContentState();
}

class _PlayersScreenContentState extends State<_PlayersScreenContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlayersViewModel>();
    final isTablet = ResponsiveUtils.isTablet(context);

    return Column(
      children: [
        PlayersScreenHeader(
          onDeleteSelected: () => _showMultiDeleteDialog(context, viewModel),
          onOpenFilter: () => _showFilterBottomSheet(context),
        ),

        // 본문
        Expanded(
          child: Consumer<PlayersViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.players.isEmpty && viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (viewModel.players.isEmpty) {
                return const Center(child: Text('No players found.'));
              }

              return ListView.builder(
                controller: _scrollController,
                padding: isTablet
                    ? const EdgeInsets.symmetric(
                        horizontal: 32.0,
                        vertical: 16.0,
                      )
                    : EdgeInsets.zero,
                itemCount:
                    viewModel.players.length + (viewModel.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index < viewModel.players.length) {
                    final player = viewModel.players[index];
                    return PlayerListEntry(
                      player: player,
                      onDelete: () =>
                          _showDeleteDialog(context, viewModel, player),
                    );
                  } else {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  void _onScroll() {
    if (!mounted) return;
    final viewModel = context.read<PlayersViewModel>();

    final double triggerThreshold = ResponsiveUtils.isTablet(context)
        ? 250.0
        : 200.0;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - triggerThreshold) {
      viewModel.loadMore();
    }
  }

  void _showFilterBottomSheet(BuildContext context) async {
    final viewModel = context.read<PlayersViewModel>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ChangeNotifierProvider.value(
          value: viewModel,
          child: const PlayersFilterBottomSheet(),
        );
      },
    );

    // 바텀 시트가 닫힌 후 필터 일괄 적용하여 쿼리 패치
    viewModel.applyFilters();
  }

  void _showDeleteDialog(
    BuildContext context,
    PlayersViewModel viewModel,
    Player player,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmationDialog(
          title: '멤버 삭제',
          message: '${player.name} 멤버를 삭제하시겠습니까?',
          confirmText: '삭제',
          isDestructive: true,
          onConfirm: () {
            viewModel.deletePlayer(player);
          },
        );
      },
    );
  }

  void _showMultiDeleteDialog(
    BuildContext context,
    PlayersViewModel viewModel,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ConfirmationDialog(
          title: '멤버 삭제',
          message: '선택한 ${viewModel.selectedPlayerIds.length}명의 멤버를 삭제하시겠습니까?',
          confirmText: '삭제',
          isDestructive: true,
          onConfirm: () {
            viewModel.deleteSelectedPlayers();
          },
        );
      },
    );
  }
}
