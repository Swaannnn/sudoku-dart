class SudokuCell {
  final int row;
  final int col;
  final int value;
  final bool isOriginal;

  final Set<int> notes;

  const SudokuCell({
    required this.row,
    required this.col,
    this.value = 0,
    this.isOriginal = false,
    this.notes = const {},
  });

  bool get isEmpty => value == 0;

  SudokuCell copyWith({
    int? row,
    int? col,
    int? value,
    bool? isOriginal,
    Set<int>? notes,
  }) {
    return SudokuCell(
      row: row ?? this.row,
      col: col ?? this.col,
      value: value ?? this.value,
      isOriginal: isOriginal ?? this.isOriginal,
      notes: notes ?? this.notes,
    );
  }
}
