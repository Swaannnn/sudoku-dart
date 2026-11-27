import 'package:flutter/material.dart';
import '../services/sudoku_api_service.dart';

class GameHeader extends StatelessWidget {
  final SudokuDifficulty difficulty;
  final ValueChanged<SudokuDifficulty> onDifficultyChanged;
  final VoidCallback onNewGame;
  final String formattedTime;
  final bool isLoading;

  const GameHeader({
    super.key,
    required this.difficulty,
    required this.onDifficultyChanged,
    required this.onNewGame,
    required this.formattedTime,
    this.isLoading = false,
  });

  static const double _itemHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              height: _itemHeight,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<SudokuDifficulty>(
                  value: difficulty,
                  isDense: true,
                  icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  items: SudokuDifficulty.values.map((level) {
                    return DropdownMenuItem<SudokuDifficulty>(
                      value: level,
                      child: Text(level.label),
                    );
                  }).toList(),
                  onChanged: isLoading
                      ? null
                      : (newDiff) {
                          if (newDiff != null && newDiff != difficulty) {
                            onDifficultyChanged(newDiff);
                          }
                        },
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: _itemHeight,
              width: _itemHeight,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: isLoading ? null : onNewGame,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.refresh,
                            size: 20,
                            color: Colors.black87,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Container(
          height: _itemHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Icon(Icons.timer_outlined, size: 18, color: Colors.grey.shade700),
              const SizedBox(width: 6),
              Text(
                formattedTime,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
