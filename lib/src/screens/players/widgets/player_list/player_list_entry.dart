import 'package:flutter/material.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/screens/players/view_models/players_view_model.dart';
import 'package:hotswing/src/screens/players/widgets/player_edit/player_edit_form.dart';
import 'package:hotswing/src/screens/players/widgets/player_list/player_list_tile.dart';
import 'package:provider/provider.dart';

/// 멤버 목록의 단일 항목. 선택 체크박스, 정보 타일, 펼침형 수정 폼으로 구성됩니다.
class PlayerListEntry extends StatelessWidget {
  final Player player;
  final VoidCallback onDelete;

  const PlayerListEntry({
    super.key,
    required this.player,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlayersViewModel>();
    final isSelected = viewModel.selectedPlayerIds.contains(player.id);
    final isEditing = player.id == viewModel.editingPlayerId;

    return Column(
      children: [
        GestureDetector(
          onLongPress: () {
            if (!viewModel.isSelectionMode) {
              viewModel.setSelectionMode(true);
              viewModel.toggleSelection(player.id);
            }
          },
          onTap: () {
            if (viewModel.isSelectionMode) {
              viewModel.toggleSelection(player.id);
            }
          },
          child: Row(
            children: [
              if (viewModel.isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (bool? value) {
                    viewModel.toggleSelection(player.id);
                  },
                ),
              Expanded(
                child: PlayerListTile(
                  player: player,
                  onDelete: viewModel.isSelectionMode ? null : onDelete,
                  onEdit: viewModel.isSelectionMode
                      ? null
                      : () => viewModel.toggleEditMode(player.id),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: isEditing
              ? PlayerEditForm(
                  player: player,
                  onCancel: () => viewModel.toggleEditMode(null),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
