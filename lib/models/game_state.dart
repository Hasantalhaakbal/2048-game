import 'tile.dart';

/// Represents the current state of the 2048 game
class GameState {
  final List<List<Tile>> board;
  final int score;
  final int highScore;
  final bool isGameOver;
  final bool isGameWon;
  final bool canUndo;

  const GameState({
    required this.board,
    required this.score,
    required this.highScore,
    this.isGameOver = false,
    this.isGameWon = false,
    this.canUndo = false,
  });

  /// Create a copy of this game state with updated properties
  GameState copyWith({
    List<List<Tile>>? board,
    int? score,
    int? highScore,
    bool? isGameOver,
    bool? isGameWon,
    bool? canUndo,
  }) {
    return GameState(
      board: board ?? this.board,
      score: score ?? this.score,
      highScore: highScore ?? this.highScore,
      isGameOver: isGameOver ?? this.isGameOver,
      isGameWon: isGameWon ?? this.isGameWon,
      canUndo: canUndo ?? this.canUndo,
    );
  }

  /// Get all tiles as a flat list
  List<Tile> get allTiles {
    final List<Tile> tiles = [];
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        tiles.add(board[row][col]);
      }
    }
    return tiles;
  }

  /// Get all non-empty tiles
  List<Tile> get nonEmptyTiles {
    return allTiles.where((tile) => tile.isNotEmpty).toList();
  }

  /// Get all empty positions
  List<Position> get emptyPositions {
    final List<Position> positions = [];
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        if (board[row][col].isEmpty) {
          positions.add(Position(row, col));
        }
      }
    }
    return positions;
  }

  /// Check if the board is full
  bool get isBoardFull {
    return emptyPositions.isEmpty;
  }

  /// Check if there are any possible moves
  bool get hasPossibleMoves {
    if (!isBoardFull) return true;

    // Check for possible merges
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        final currentTile = board[row][col];
        if (currentTile.isEmpty) continue;

        // Check right neighbor
        if (col < 3 && board[row][col + 1].value == currentTile.value) {
          return true;
        }
        // Check bottom neighbor
        if (row < 3 && board[row + 1][col].value == currentTile.value) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GameState &&
        other.score == score &&
        other.highScore == highScore &&
        other.isGameOver == isGameOver &&
        other.isGameWon == isGameWon &&
        other.canUndo == canUndo &&
        _boardsEqual(other.board, board);
  }

  @override
  int get hashCode {
    return Object.hash(score, highScore, isGameOver, isGameWon, canUndo, board);
  }

  bool _boardsEqual(List<List<Tile>> board1, List<List<Tile>> board2) {
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        if (board1[row][col] != board2[row][col]) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  String toString() {
    return 'GameState(score: $score, highScore: $highScore, isGameOver: $isGameOver, isGameWon: $isGameWon)';
  }
}

/// Represents a position on the game board
class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.row == row && other.col == col;
  }

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Position($row, $col)';
}
