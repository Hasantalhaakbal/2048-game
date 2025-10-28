import 'dart:math';
import 'tile.dart';
import 'game_state.dart';

/// Manages the game board logic for the 2048 game
class GameBoard {
  static const int boardSize = 4;
  static const int initialTiles = 2;

  /// Create an empty game board
  static List<List<Tile>> createEmptyBoard() {
    final List<List<Tile>> board = [];
    for (int row = 0; row < boardSize; row++) {
      final List<Tile> rowTiles = [];
      for (int col = 0; col < boardSize; col++) {
        rowTiles.add(Tile(value: 0, row: row, col: col));
      }
      board.add(rowTiles);
    }
    return board;
  }

  /// Initialize a new game with random tiles
  static GameState initializeGame(int highScore) {
    final board = createEmptyBoard();
    final random = Random();
    
    // Add initial tiles
    for (int i = 0; i < initialTiles; i++) {
      addRandomTile(board, random);
    }

    return GameState(
      board: board,
      score: 0,
      highScore: highScore,
    );
  }

  /// Add a random tile (2 or 4) to an empty position
  static void addRandomTile(List<List<Tile>> board, Random random) {
    final emptyPositions = <Position>[];
    
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        if (board[row][col].isEmpty) {
          emptyPositions.add(Position(row, col));
        }
      }
    }

    if (emptyPositions.isNotEmpty) {
      final position = emptyPositions[random.nextInt(emptyPositions.length)];
      final value = random.nextDouble() < 0.9 ? 2 : 4; // 90% chance for 2, 10% for 4
      
      board[position.row][position.col] = Tile(
        value: value,
        row: position.row,
        col: position.col,
        isNew: true,
      );
    }
  }

  /// Move tiles in a specific direction
  static GameState move(GameState currentState, Direction direction) {
    final board = _copyBoard(currentState.board);
    int scoreGained = 0;
    bool moved = false;

    switch (direction) {
      case Direction.left:
        for (int row = 0; row < boardSize; row++) {
          final result = _moveRow(board[row], true);
          scoreGained += result.score;
          if (result.moved) moved = true;
        }
        break;
      case Direction.right:
        for (int row = 0; row < boardSize; row++) {
          final result = _moveRow(board[row], false);
          scoreGained += result.score;
          if (result.moved) moved = true;
        }
        break;
      case Direction.up:
        for (int col = 0; col < boardSize; col++) {
          final column = <Tile>[];
          for (int row = 0; row < boardSize; row++) {
            column.add(board[row][col]);
          }
          final result = _moveRow(column, true);
          scoreGained += result.score;
          if (result.moved) moved = true;
          
          // Update the board with the moved column
          for (int row = 0; row < boardSize; row++) {
            board[row][col] = column[row];
          }
        }
        break;
      case Direction.down:
        for (int col = 0; col < boardSize; col++) {
          final column = <Tile>[];
          for (int row = 0; row < boardSize; row++) {
            column.add(board[row][col]);
          }
          final result = _moveRow(column, false);
          scoreGained += result.score;
          if (result.moved) moved = true;
          
          // Update the board with the moved column
          for (int row = 0; row < boardSize; row++) {
            board[row][col] = column[row];
          }
        }
        break;
    }

    if (moved) {
      // Add a new random tile
      addRandomTile(board, Random());
      
      // Check for win condition (2048 tile)
      bool gameWon = false;
      for (int row = 0; row < boardSize; row++) {
        for (int col = 0; col < boardSize; col++) {
          if (board[row][col].value == 2048) {
            gameWon = true;
            break;
          }
        }
        if (gameWon) break;
      }

      final newScore = currentState.score + scoreGained;
      final newHighScore = max(newScore, currentState.highScore);
      
      // Check for game over
      final gameOver = _isGameOver(board);

      return currentState.copyWith(
        board: board,
        score: newScore,
        highScore: newHighScore,
        isGameWon: gameWon,
        isGameOver: gameOver,
      );
    }

    return currentState;
  }

  /// Move a single row and return the score gained and whether any movement occurred
  static _MoveResult _moveRow(List<Tile> row, bool leftToRight) {
    // Remove empty tiles
    final nonEmptyTiles = row.where((tile) => tile.isNotEmpty).toList();
    
    if (nonEmptyTiles.isEmpty) {
      return _MoveResult(0, false);
    }

    // Merge adjacent tiles with the same value
    final mergedTiles = <Tile>[];
    int scoreGained = 0;
    int i = 0;

    while (i < nonEmptyTiles.length) {
      if (i < nonEmptyTiles.length - 1 && 
          nonEmptyTiles[i].value == nonEmptyTiles[i + 1].value) {
        // Merge tiles
        final mergedValue = nonEmptyTiles[i].value * 2;
        scoreGained += mergedValue;
        
        mergedTiles.add(Tile(
          value: mergedValue,
          row: nonEmptyTiles[i].row,
          col: nonEmptyTiles[i].col,
          isMerged: true,
        ));
        i += 2; // Skip the next tile as it's been merged
      } else {
        mergedTiles.add(nonEmptyTiles[i]);
        i++;
      }
    }

    // Create new row with proper positioning
    final newRow = <Tile>[];
    final startIndex = leftToRight ? 0 : boardSize - mergedTiles.length;
    
    for (int j = 0; j < boardSize; j++) {
      final tileIndex = leftToRight ? j : boardSize - 1 - j;
      final sourceIndex = leftToRight ? j : mergedTiles.length - 1 - j;
      
      if (sourceIndex >= 0 && sourceIndex < mergedTiles.length) {
        newRow.add(mergedTiles[sourceIndex].copyWith(
          row: mergedTiles[sourceIndex].row,
          col: tileIndex,
        ));
      } else {
        newRow.add(Tile(value: 0, row: mergedTiles.isNotEmpty ? mergedTiles.first.row : 0, col: tileIndex));
      }
    }

    // Update the original row
    for (int j = 0; j < boardSize; j++) {
      row[j] = newRow[j];
    }

    return _MoveResult(scoreGained, true);
  }

  /// Check if the game is over (no possible moves)
  static bool _isGameOver(List<List<Tile>> board) {
    // Check if there are empty spaces
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        if (board[row][col].isEmpty) {
          return false;
        }
      }
    }

    // Check for possible merges
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        final currentValue = board[row][col].value;
        
        // Check right neighbor
        if (col < boardSize - 1 && board[row][col + 1].value == currentValue) {
          return false;
        }
        // Check bottom neighbor
        if (row < boardSize - 1 && board[row + 1][col].value == currentValue) {
          return false;
        }
      }
    }

    return true;
  }

  /// Create a deep copy of the board
  static List<List<Tile>> _copyBoard(List<List<Tile>> board) {
    final newBoard = <List<Tile>>[];
    for (int row = 0; row < boardSize; row++) {
      final newRow = <Tile>[];
      for (int col = 0; col < boardSize; col++) {
        newRow.add(board[row][col]);
      }
      newBoard.add(newRow);
    }
    return newBoard;
  }
}

/// Represents the direction of movement
enum Direction {
  left,
  right,
  up,
  down,
}

/// Result of a move operation
class _MoveResult {
  final int score;
  final bool moved;

  const _MoveResult(this.score, this.moved);
}
