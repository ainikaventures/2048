import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_colors.dart';
import 'tile_widget.dart';

class GameBoard extends StatelessWidget {
  final double boardSize;

  const GameBoard({super.key, required this.boardSize});

  static const int grid = GameProvider.gridSize;
  static const double gap = 10.0;

  double get _cellSize => (boardSize - gap * (grid + 1)) / grid;

  double _left(int col) => gap + col * (_cellSize + gap);
  double _top(int row) => gap + row * (_cellSize + gap);

  @override
  Widget build(BuildContext context) {
    final tiles = context.watch<GameProvider>().tiles;

    return Container(
      width: boardSize,
      height: boardSize,
      decoration: BoxDecoration(
        color: AppColors.boardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Empty cells
          for (int r = 0; r < grid; r++)
            for (int c = 0; c < grid; c++)
              Positioned(
                left: _left(c),
                top: _top(r),
                child: Container(
                  width: _cellSize,
                  height: _cellSize,
                  decoration: BoxDecoration(
                    color: AppColors.cellEmpty,
                    borderRadius: BorderRadius.circular(_cellSize * 0.12),
                  ),
                ),
              ),

          // Tiles with sliding animation
          for (final tile in tiles)
            AnimatedPositioned(
              key: ValueKey(tile.id),
              duration: GameProvider.moveDuration,
              curve: Curves.easeInOut,
              left: _left(tile.col),
              top: _top(tile.row),
              child: TileWidget(
                tile: tile,
                size: _cellSize,
              ),
            ),
        ],
      ),
    );
  }
}
