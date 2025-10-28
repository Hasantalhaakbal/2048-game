import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_board.dart';
import '../models/game_state.dart';
import 'tile_widget.dart';

/// Widget that displays the 4x4 game board with gesture detection
class GameBoardWidget extends StatefulWidget {
  final GameState gameState;
  final Function(Direction) onSwipe;
  final AnimationController animationController;
  final bool isDarkMode;

  const GameBoardWidget({
    super.key,
    required this.gameState,
    required this.onSwipe,
    required this.animationController,
    required this.isDarkMode,
  });

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget> {
  @override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FocusScope.of(context).requestFocus(FocusNode());
  });
}

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanEnd: _handlePanEnd,
      onPanUpdate: _handlePanUpdate,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFBBADA0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 16,
            itemBuilder: (context, index) {
              final row = index ~/ 4;
              final col = index % 4;
              final tile = widget.gameState.board[row][col];
              
              return TileWidget(
                tile: tile,
                isDarkMode: widget.isDarkMode,
                animationController: widget.animationController,
              );
            },
          ),
        ),
      ),
    );
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    // This method can be used for visual feedback during panning
  }

  void _handlePanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    const double minVelocity = 100;

    if (velocity.dx.abs() > velocity.dy.abs()) {
      // Horizontal swipe
      if (velocity.dx > minVelocity) {
        _onSwipe(Direction.right);
      } else if (velocity.dx < -minVelocity) {
        _onSwipe(Direction.left);
      }
    } else {
      // Vertical swipe
      if (velocity.dy > minVelocity) {
        _onSwipe(Direction.down);
      } else if (velocity.dy < -minVelocity) {
        _onSwipe(Direction.up);
      }
    }
  }

  void _onSwipe(Direction direction) {
    HapticFeedback.lightImpact();
    widget.onSwipe(direction);
  }
}
