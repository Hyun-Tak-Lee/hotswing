import 'package:flutter/material.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/players/view_models/players_view_model.dart';
import 'package:hotswing/src/screens/players/widgets/player_search_field.dart';
import 'package:provider/provider.dart';

/// 멤버 화면 상단의 검색, 선택 모드, 일괄 삭제, 필터 액션을 제공하는 헤더 위젯.
class PlayersScreenHeader extends StatelessWidget {
  final VoidCallback onDeleteSelected;
  final VoidCallback onOpenFilter;

  const PlayersScreenHeader({
    super.key,
    required this.onDeleteSelected,
    required this.onOpenFilter,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlayersViewModel>();
    final playerColors = context.playerColors;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            playerColors.playerHeaderGradientStart,
            playerColors.playerHeaderGradientEnd,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: kToolbarHeight,
          child: Row(
            children: [
              // 좌측 영역
              if (viewModel.isSelectionMode)
                IconButton(
                  icon: Icon(Icons.close, color: playerColors.playerHeaderFg),
                  onPressed: () => viewModel.setSelectionMode(false),
                )
              else
                const SizedBox(width: 8),

              Expanded(
                child: Center(
                  child: viewModel.isSelectionMode
                      ? Text(
                          '${viewModel.selectedPlayerIds.length} 선택됨',
                          style: TextStyle(
                            color: playerColors.playerHeaderFg,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : PlayerSearchField(onChanged: viewModel.setSearchQuery),
                ),
              ),

              // 액션 버튼
              if (viewModel.isSelectionMode) ...[
                TextButton(
                  onPressed: () => viewModel.selectAll(),
                  child: Text(
                    'All',
                    style: TextStyle(
                      color: playerColors.playerHeaderFg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: playerColors.playerHeaderFg),
                  onPressed: onDeleteSelected,
                ),
              ] else ...[
                IconButton(
                  icon: Icon(
                    Icons.checklist,
                    color: playerColors.playerHeaderFg,
                  ),
                  onPressed: () => viewModel.setSelectionMode(true),
                ),
              ],
              IconButton(
                icon: Icon(Icons.sort, color: playerColors.playerHeaderFg),
                onPressed: onOpenFilter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
