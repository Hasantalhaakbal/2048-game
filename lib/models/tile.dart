/// Represents a single tile in the 2048 game
class Tile {
  final int value;
  final int row;
  final int col;
  final bool isNew;
  final bool isMerged;

  const Tile({
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
  });

  /// Create a copy of this tile with updated properties
  Tile copyWith({
    int? value,
    int? row,
    int? col,
    bool? isNew,
    bool? isMerged,
  }) {
    return Tile(
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }

  /// Check if this tile is empty (value 0)
  bool get isEmpty => value == 0;

  /// Check if this tile has a value
  bool get isNotEmpty => value != 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Tile &&
        other.value == value &&
        other.row == row &&
        other.col == col &&
        other.isNew == isNew &&
        other.isMerged == isMerged;
  }

  @override
  int get hashCode {
    return Object.hash(value, row, col, isNew, isMerged);
  }

  @override
  String toString() {
    return 'Tile(value: $value, row: $row, col: $col, isNew: $isNew, isMerged: $isMerged)';
  }
}
