import 'package:flutter/material.dart';
import '../models/tile.dart';

/// Widget that displays a single tile with animations
class TileWidget extends StatefulWidget {
  final Tile tile;
  final bool isDarkMode;
  final AnimationController animationController;

  const TileWidget({
    super.key,
    required this.tile,
    required this.isDarkMode,
    required this.animationController,
  });

  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    if (widget.tile.isNew || widget.tile.isMerged) {
      _scaleController.forward();
    }
  }

  @override
  void didUpdateWidget(TileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tile.isNew || widget.tile.isMerged) {
      _scaleController.reset();
      _scaleController.forward();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              color: _getTileColor(),
              borderRadius: BorderRadius.circular(4),
              boxShadow: widget.tile.isNotEmpty
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: widget.tile.isNotEmpty
                  ? Text(
                      widget.tile.value.toString(),
                      style: TextStyle(
                        color: _getTextColor(),
                        fontSize: _getFontSize(),
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }

  Color _getTileColor() {
    if (widget.tile.isEmpty) {
      return widget.isDarkMode 
          ? const Color(0xFF3C3C3C) 
          : const Color(0xFFCDC1B4);
    }

    // Color scheme based on tile value
    const colorMap = {
      2: Color(0xFFEEE4DA),
      4: Color(0xFFEDE0C8),
      8: Color(0xFFF2B179),
      16: Color(0xFFF59563),
      32: Color(0xFFF67C5F),
      64: Color(0xFFF65E3B),
      128: Color(0xFFEDCF72),
      256: Color(0xFFEDCC61),
      512: Color(0xFFEDC850),
      1024: Color(0xFFEDC53F),
      2048: Color(0xFFEDC22E),
    };

    return colorMap[widget.tile.value] ?? const Color(0xFF3C3A32);
  }

  Color _getTextColor() {
    if (widget.tile.value <= 4) {
      return widget.isDarkMode ? const Color(0xFF776E65) : const Color(0xFF776E65);
    }
    return Colors.white;
  }

  double _getFontSize() {
    if (widget.tile.value < 100) return 24;
    if (widget.tile.value < 1000) return 20;
    if (widget.tile.value < 10000) return 16;
    return 12;
  }
}
