import 'package:flutter/material.dart';
import '../models/sudoku_cell.dart';

class SudokuCellWidget extends StatelessWidget {
  final SudokuCell cell;
  final bool isSelected;
  final bool isRelated;
  final bool isSameValue;
  final bool hasError;
  final VoidCallback? onTap;

  const SudokuCellWidget({
    super.key,
    required this.cell,
    this.isSelected = false,
    this.isRelated = false,
    this.isSameValue = false,
    this.hasError = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const thickBorder = BorderSide(color: Colors.black87, width: 2.0);
    const thinBorder = BorderSide(color: Colors.black26, width: 0.5);

    final border = Border(
      top: cell.row % 3 == 0 ? thickBorder : thinBorder,
      left: cell.col % 3 == 0 ? thickBorder : thinBorder,
      bottom: cell.row == 8 ? thickBorder : thinBorder,
      right: cell.col == 8 ? thickBorder : thinBorder,
    );

    Color backgroundColor = Colors.white;
    if (isSelected) {
      backgroundColor = hasError && !cell.isOriginal
          ? Colors.red.shade100
          : Colors.blue.shade200;
    } else if (hasError && !cell.isOriginal) {
      backgroundColor = Colors.red.shade50;
    } else if (isSameValue && !cell.isEmpty) {
      backgroundColor = Colors.blue.shade100;
    } else if (isRelated) {
      backgroundColor = Colors.blue.shade50;
    }

    final textColor = cell.isOriginal
        ? Colors.black87
        : (hasError ? Colors.red.shade700 : Colors.blue.shade800);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: border,
        ),
        child: Center(
          child: cell.isEmpty
              ? _buildNotesGrid()
              : Text(
                  '${cell.value}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: (cell.isOriginal || hasError)
                        ? FontWeight.bold
                        : FontWeight.w600,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildNotesGrid() {
    if (cell.notes.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Column(
        children: List.generate(3, (r) {
          return Expanded(
            child: Row(
              children: List.generate(3, (c) {
                final noteNumber = r * 3 + c + 1;
                final hasNote = cell.notes.contains(noteNumber);
                return Expanded(
                  child: Center(
                    child: Text(
                      hasNote ? '$noteNumber' : '',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                        height: 1.0,
                      ),
                    ),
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
