import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/game_controller.dart';
import '../models/game_board.dart';
import '../models/game_state.dart';
import '../models/tile.dart';
import '../widgets/game_board_widget.dart';
import '../widgets/score_widget.dart';
import '../widgets/game_over_dialog.dart';

/// Main game screen for the 2048 game
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameController _gameController;
  late AnimationController _animationController;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _gameController = GameController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _initializeGame();
  }

  Future<void> _initializeGame() async {
    await _gameController.initialize();
    _gameController.gameStateStream.listen((gameState) {
      if (mounted) {
        setState(() {});
        _animationController.forward().then((_) {
          _animationController.reset();
        });
      }
    });
  }

  @override
  void dispose() {
    _gameController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleSwipe(Direction direction) {
    _gameController.makeMove(direction);
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameOverDialog(
        score: _gameController.gameState.score,
        highScore: _gameController.gameState.highScore,
        onRestart: () {
          Navigator.of(context).pop();
          _gameController.restart();
        },
        onNewGame: () {
          Navigator.of(context).pop();
          _gameController.newGame();
        },
      ),
    );
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<GameState>(
      stream: _gameController.gameStateStream,
      builder: (context, snapshot) {
        final gameState = snapshot.data ?? _gameController.gameState;
        
        // Show game over dialog if game is over
        if (gameState.isGameOver && snapshot.hasData) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showGameOverDialog();
          });
        }

        return Theme(
          data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
          child: Scaffold(
            backgroundColor: _isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
            appBar: AppBar(
              title: const Text(
                '2048',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
              ),
              centerTitle: true,
              backgroundColor: _isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFF8F7A66),
              foregroundColor: Colors.white,
              elevation: 0,
              actions: [
                IconButton(
                  icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
                  onPressed: _toggleTheme,
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => _gameController.restart(),
                ),
              ],
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Score display
                    ScoreWidget(
                      score: gameState.score,
                      highScore: gameState.highScore,
                      isDarkMode: _isDarkMode,
                    ),
                    const SizedBox(height: 20),
                    
                    // Game board
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: GameBoardWidget(
                            gameState: gameState,
                            onSwipe: _handleSwipe,
                            animationController: _animationController,
                            isDarkMode: _isDarkMode,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Game instructions
                    Text(
                      'Swipe to move tiles. Join tiles with the same number to create 2048!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isDarkMode ? Colors.white70 : Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
