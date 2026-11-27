import 'package:flutter/material.dart';
import '../models/sudoku_cell.dart';
import 'sudoku_cell_widget.dart';

class SudokuBoard extends StatelessWidget {
  final List<List<SudokuCell>> board;
  final int? selectedRow;
  final int? selectedCol;
  final void Function(int row, int col) onCellTap;
  final bool Function(int row, int col) hasError;

  const SudokuBoard({
    super.key,
    required this.board,
    required this.selectedRow,
    required this.selectedCol,
    required this.onCellTap,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final selectedValue = (selectedRow != null && selectedCol != null)
        ? board[selectedRow!][selectedCol!].value
        : null;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Column(
        children: List.generate(9, (row) {
          return Expanded(
            child: Row(
              children: List.generate(9, (col) {
                final cell = board[row][col];
                final isSelected = selectedRow == row && selectedCol == col;

                final isRelated = selectedRow != null &&
                    selectedCol != null &&
                    (selectedRow == row ||
                        selectedCol == col ||
                        (selectedRow! ~/ 3 == row ~/ 3 && selectedCol! ~/ 3 == col ~/ 3));

                final isSameValue = selectedValue != null &&
                    selectedValue != 0 &&
                    cell.value == selectedValue;

                return Expanded(
                  child: SudokuCellWidget(
                    cell: cell,
                    isSelected: isSelected,
                    isRelated: isRelated,
                    isSameValue: isSameValue,
                    hasError: hasError(row, col),
                    onTap: () => onCellTap(row, col),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}
