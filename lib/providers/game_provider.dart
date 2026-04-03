import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tile_model.dart';

enum SwipeDirection { left, right, up, down }

class GameProvider extends ChangeNotifier {
  static const int gridSize = 4;
  static const Duration moveDuration = Duration(milliseconds: 120);
  static const Duration spawnDuration = Duration(milliseconds: 200);

  final _rng = Random();
  late SharedPreferences _prefs;

  List<TileModel> _tiles = [];
  int _score = 0;
  int _bestScore = 0;
  bool _gameOver = false;
  bool _gameWon = false;
  bool _continueAfterWin = false;
  bool _isMoving = false;

  List<TileModel> get tiles => List.unmodifiable(_tiles);
  int get score => _score;
  int get bestScore => _bestScore;
  bool get gameOver => _gameOver;
  bool get gameWon => _gameWon && !_continueAfterWin;
  bool get isMoving => _isMoving;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _bestScore = _prefs.getInt('best_score') ?? 0;
    newGame();
  }

  void newGame() {
    _tiles = [];
    _score = 0;
    _gameOver = false;
    _gameWon = false;
    _continueAfterWin = false;
    _isMoving = false;
    _spawnTile();
    _spawnTile();
    notifyListeners();
  }

  void continueGame() {
    _continueAfterWin = true;
    notifyListeners();
  }

  Future<void> move(SwipeDirection direction) async {
    if (_isMoving || _gameOver) return;
    if (_gameWon && !_continueAfterWin) return;

    // Build 4x4 grid of tile ids (null = empty)
    final grid = List.generate(gridSize, (_) => List<TileModel?>.filled(gridSize, null));
    for (final t in _tiles) {
      grid[t.row][t.col] = t;
    }

    // Slide and merge, collect updated tiles and score delta
    int scoreDelta = 0;
    final List<TileModel> moved = [];
    final List<int> mergedIds = []; // ids of tiles that got absorbed

    switch (direction) {
      case SwipeDirection.left:
        _slideLeft(grid, moved, mergedIds, (s) => scoreDelta += s);
      case SwipeDirection.right:
        _slideRight(grid, moved, mergedIds, (s) => scoreDelta += s);
      case SwipeDirection.up:
        _slideUp(grid, moved, mergedIds, (s) => scoreDelta += s);
      case SwipeDirection.down:
        _slideDown(grid, moved, mergedIds, (s) => scoreDelta += s);
    }

    // Check if anything moved
    bool changed = false;
    for (final t in moved) {
      final original = _tiles.firstWhere((o) => o.id == t.id);
      if (original.row != t.row || original.col != t.col || original.value != t.value) {
        changed = true;
        break;
      }
    }
    if (!changed && mergedIds.isEmpty) return;

    _isMoving = true;

    // Update tile positions (triggers AnimatedPositioned)
    _tiles = moved;
    notifyListeners();

    // Wait for slide animation
    await Future.delayed(moveDuration);

    // Remove merged-source tiles, mark merged-target tiles, update score
    _tiles = _tiles.where((t) => !mergedIds.contains(t.id)).toList();
    _tiles = _tiles.map((t) {
      if (t.isMerged) return t.copyWith(isMerged: true);
      return t;
    }).toList();

    _score += scoreDelta;
    if (_score > _bestScore) {
      _bestScore = _score;
      await _prefs.setInt('best_score', _bestScore);
    }

    // Check win (2048 reached for first time)
    if (!_continueAfterWin && _tiles.any((t) => t.value == 2048)) {
      _gameWon = true;
    }

    // Spawn new tile
    _spawnTile();
    _isMoving = false;

    // Check game over
    if (!_hasValidMoves()) {
      _gameOver = true;
    }

    notifyListeners();

    // Clear animation flags after spawn animation
    await Future.delayed(spawnDuration);
    _tiles = _tiles.map((t) => t.copyWith(isNew: false, isMerged: false)).toList();
    notifyListeners();
  }

  // ─── Grid manipulation ───────────────────────────────────────────────────

  void _slideLeft(
    List<List<TileModel?>> grid,
    List<TileModel> out,
    List<int> mergedIds,
    void Function(int) addScore,
  ) {
    for (int r = 0; r < gridSize; r++) {
      final row = [for (int c = 0; c < gridSize; c++) grid[r][c]]
          .where((t) => t != null)
          .cast<TileModel>()
          .toList();
      final merged = _mergeRow(row, mergedIds, addScore);
      for (int c = 0; c < merged.length; c++) {
        out.add(merged[c].copyWith(row: r, col: c));
      }
    }
  }

  void _slideRight(
    List<List<TileModel?>> grid,
    List<TileModel> out,
    List<int> mergedIds,
    void Function(int) addScore,
  ) {
    for (int r = 0; r < gridSize; r++) {
      final row = [for (int c = gridSize - 1; c >= 0; c--) grid[r][c]]
          .where((t) => t != null)
          .cast<TileModel>()
          .toList();
      final merged = _mergeRow(row, mergedIds, addScore);
      for (int i = 0; i < merged.length; i++) {
        out.add(merged[i].copyWith(row: r, col: gridSize - 1 - i));
      }
    }
  }

  void _slideUp(
    List<List<TileModel?>> grid,
    List<TileModel> out,
    List<int> mergedIds,
    void Function(int) addScore,
  ) {
    for (int c = 0; c < gridSize; c++) {
      final col = [for (int r = 0; r < gridSize; r++) grid[r][c]]
          .where((t) => t != null)
          .cast<TileModel>()
          .toList();
      final merged = _mergeRow(col, mergedIds, addScore);
      for (int i = 0; i < merged.length; i++) {
        out.add(merged[i].copyWith(row: i, col: c));
      }
    }
  }

  void _slideDown(
    List<List<TileModel?>> grid,
    List<TileModel> out,
    List<int> mergedIds,
    void Function(int) addScore,
  ) {
    for (int c = 0; c < gridSize; c++) {
      final col = [for (int r = gridSize - 1; r >= 0; r--) grid[r][c]]
          .where((t) => t != null)
          .cast<TileModel>()
          .toList();
      final merged = _mergeRow(col, mergedIds, addScore);
      for (int i = 0; i < merged.length; i++) {
        out.add(merged[i].copyWith(row: gridSize - 1 - i, col: c));
      }
    }
  }

  /// Merges a row/column (already stripped of nulls, in slide direction order).
  /// Returns the resulting tiles with updated values.
  List<TileModel> _mergeRow(
    List<TileModel> tiles,
    List<int> mergedIds,
    void Function(int) addScore,
  ) {
    final result = <TileModel>[];
    int i = 0;
    while (i < tiles.length) {
      if (i + 1 < tiles.length && tiles[i].value == tiles[i + 1].value) {
        final newValue = tiles[i].value * 2;
        addScore(newValue);
        // The first tile "wins" and gets doubled value; second is absorbed
        result.add(tiles[i].copyWith(value: newValue, isMerged: true));
        mergedIds.add(tiles[i + 1].id);
        i += 2;
      } else {
        result.add(tiles[i]);
        i++;
      }
    }
    return result;
  }

  // ─── Spawn ───────────────────────────────────────────────────────────────

  void _spawnTile() {
    final empty = <(int, int)>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (!_tiles.any((t) => t.row == r && t.col == c)) {
          empty.add((r, c));
        }
      }
    }
    if (empty.isEmpty) return;
    final pos = empty[_rng.nextInt(empty.length)];
    final value = _rng.nextDouble() < 0.9 ? 2 : 4;
    _tiles.add(TileModel(value: value, row: pos.$1, col: pos.$2, isNew: true));
  }

  // ─── Game over check ─────────────────────────────────────────────────────

  bool _hasValidMoves() {
    // Empty cell?
    if (_tiles.length < gridSize * gridSize) return true;
    // Adjacent equal tiles?
    final grid = List.generate(gridSize, (_) => List.filled(gridSize, 0));
    for (final t in _tiles) {
      grid[t.row][t.col] = t.value;
    }
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        final v = grid[r][c];
        if (r + 1 < gridSize && grid[r + 1][c] == v) return true;
        if (c + 1 < gridSize && grid[r][c + 1] == v) return true;
      }
    }
    return false;
  }
}
