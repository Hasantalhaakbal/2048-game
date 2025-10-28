import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_board.dart';
import '../models/game_state.dart';

/// Controller for managing the 2048 game state and logic
class GameController {
  static const String _highScoreKey = 'high_score';
  static const String _currentScoreKey = 'current_score';
  static const String _gameStateKey = 'game_state';

  GameState _gameState;
  final StreamController<GameState> _gameStateController = StreamController<GameState>.broadcast();
  SharedPreferences? _prefs;

  GameController() : _gameState = GameBoard.initializeGame(0);

  /// Stream of game state changes
  Stream<GameState> get gameStateStream => _gameStateController.stream;

  /// Current game state
  GameState get gameState => _gameState;

  /// Initialize the game controller and load saved data
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadGameState();
  }

  /// Start a new game
  Future<void> newGame() async {
    final highScore = _gameState.highScore;
    _gameState = GameBoard.initializeGame(highScore);
    _gameStateController.add(_gameState);
    await _saveGameState();
  }

  /// Make a move in the specified direction
  Future<void> makeMove(Direction direction) async {
    if (_gameState.isGameOver) return;

    final newState = GameBoard.move(_gameState, direction);
    
    if (newState != _gameState) {
      _gameState = newState;
      _gameStateController.add(_gameState);
      await _saveGameState();
    }
  }

  /// Restart the current game
  Future<void> restart() async {
    await newGame();
  }

  /// Load game state from SharedPreferences
  Future<void> _loadGameState() async {
    if (_prefs == null) return;

    try {
      final highScore = _prefs!.getInt(_highScoreKey) ?? 0;
      final currentScore = _prefs!.getInt(_currentScoreKey) ?? 0;
      
      // For now, start a new game with the saved high score
      // In a more complex implementation, you could save the entire board state
      _gameState = GameBoard.initializeGame(highScore);
      _gameStateController.add(_gameState);
    } catch (e) {
      // If loading fails, start with a fresh game
      _gameState = GameBoard.initializeGame(0);
      _gameStateController.add(_gameState);
    }
  }

  /// Save game state to SharedPreferences
  Future<void> _saveGameState() async {
    if (_prefs == null) return;

    try {
      await _prefs!.setInt(_highScoreKey, _gameState.highScore);
      await _prefs!.setInt(_currentScoreKey, _gameState.score);
    } catch (e) {
      // Handle save errors silently
    }
  }

  /// Dispose of resources
  void dispose() {
    _gameStateController.close();
  }
}
