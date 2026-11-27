import 'package:flutter/material.dart';

import '../models/sudoku_cell.dart';
import '../widgets/sudoku_board.dart';
import '../widgets/game_action_bar.dart';
import '../widgets/number_pad.dart';

class _CellChange {
  final int row;
  final int col;
  final int previousValue;
  final Set<int> previousNotes;
  final int newValue;
  final Set<int> newNotes;

  _CellChange({
    required this.row,
    required this.col,
    required this.previousValue,
    required this.previousNotes,
    required this.newValue,
    required this.newNotes,
  });

  /// Alias de compatibilité
  int get oldValue => previousValue;
  Set<int> get oldNotes => previousNotes;
}

class _GameMove {
  final List<_CellChange> changes;
  final int selectedRow;
  final int selectedCol;

  _GameMove({
    required this.changes,
    required this.selectedRow,
    required this.selectedCol,
  });
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<List<SudokuCell>> _board;

  int? _selectedRow;
  int? _selectedCol;

  bool _isNoteMode = false;

  String? _statusErrorMessage;

  final List<_GameMove> _history = [];

  @override
  void initState() {
    super.initState();
    _initExampleBoard();
  }

  void _initExampleBoard() {
    const rawGrid = [
      [5, 3, 0, 0, 7, 0, 0, 0, 0],
      [6, 0, 0, 1, 9, 5, 0, 0, 0],
      [0, 9, 8, 0, 0, 0, 0, 6, 0],
      [8, 0, 0, 0, 6, 0, 0, 0, 3],
      [4, 0, 0, 8, 0, 3, 0, 0, 1],
      [7, 0, 0, 0, 2, 0, 0, 0, 6],
      [0, 6, 0, 0, 0, 0, 2, 8, 0],
      [0, 0, 0, 4, 1, 9, 0, 0, 5],
      [0, 0, 0, 0, 8, 0, 0, 7, 9],
    ];

    _board = List.generate(9, (row) {
      return List.generate(9, (col) {
        final val = rawGrid[row][col];
        return SudokuCell(row: row, col: col, value: val, isOriginal: val != 0);
      });
    });
    _statusErrorMessage = null;
  }

  Map<int, int> get _remainingCounts {
    final counts = {for (int i = 1; i <= 9; i++) i: 9};
    for (final row in _board) {
      for (final cell in row) {
        if (cell.value >= 1 && cell.value <= 9) {
          counts[cell.value] = (counts[cell.value] ?? 9) - 1;
        }
      }
    }
    return counts;
  }

  bool _hasConflict(int row, int col) {
    final cell = _board[row][col];
    if (cell.isEmpty) return false;

    final targetVal = cell.value;

    for (int c = 0; c < 9; c++) {
      if (c != col && _board[row][c].value == targetVal) {
        return true;
      }
    }

    for (int r = 0; r < 9; r++) {
      if (r != row && _board[r][col].value == targetVal) {
        return true;
      }
    }

    final startBlockRow = (row ~/ 3) * 3;
    final startBlockCol = (col ~/ 3) * 3;
    for (int r = startBlockRow; r < startBlockRow + 3; r++) {
      for (int c = startBlockCol; c < startBlockCol + 3; c++) {
        if ((r != row || c != col) && _board[r][c].value == targetVal) {
          return true;
        }
      }
    }

    return false;
  }

  void _checkGameCompletion() {
    bool isFull = true;
    for (final row in _board) {
      for (final cell in row) {
        if (cell.isEmpty) {
          isFull = false;
          break;
        }
      }
      if (!isFull) break;
    }

    if (!isFull) {
      if (_statusErrorMessage != null) {
        setState(() {
          _statusErrorMessage = null;
        });
      }
      return;
    }

    bool hasAnyConflict = false;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_hasConflict(r, c)) {
          hasAnyConflict = true;
          break;
        }
      }
      if (hasAnyConflict) break;
    }

    if (!hasAnyConflict) {
      setState(() {
        _statusErrorMessage = null;
      });
      _showVictoryDialog();
    } else {
      setState(() {
        _statusErrorMessage =
            'La grille est remplie mais contient des erreurs.';
      });
    }
  }

  void _showVictoryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(children: const [Text('Félicitations !')]),
          content: const Text(
            'Vous avez résolu cette grille de Sudoku avec succès !',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                _clearAllBoard();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Recommencer'),
            ),
          ],
        );
      },
    );
  }

  void _onCellTap(int row, int col) {
    setState(() {
      if (_selectedRow == row && _selectedCol == col) {
        _selectedRow = null;
        _selectedCol = null;
      } else {
        _selectedRow = row;
        _selectedCol = col;
      }
    });
  }

  void _onNumberSelected(int number) {
    if (_selectedRow == null || _selectedCol == null) return;

    final targetRow = _selectedRow!;
    final targetCol = _selectedCol!;
    final cell = _board[targetRow][targetCol];

    if (cell.isOriginal) return;

    final changes = <_CellChange>[];

    if (_isNoteMode) {
      final updatedNotes = Set<int>.from(cell.notes);
      if (updatedNotes.contains(number)) {
        updatedNotes.remove(number);
      } else {
        updatedNotes.add(number);
      }

      changes.add(
        _CellChange(
          row: targetRow,
          col: targetCol,
          previousValue: cell.value,
          previousNotes: cell.notes,
          newValue: cell.value,
          newNotes: updatedNotes,
        ),
      );

      setState(() {
        _board[targetRow][targetCol] = cell.copyWith(notes: updatedNotes);
      });
    } else {
      final newValue = (cell.value == number) ? 0 : number;

      changes.add(
        _CellChange(
          row: targetRow,
          col: targetCol,
          previousValue: cell.value,
          previousNotes: cell.notes,
          newValue: newValue,
          newNotes: const {},
        ),
      );

      if (newValue != 0) {
        final startBlockRow = (targetRow ~/ 3) * 3;
        final startBlockCol = (targetCol ~/ 3) * 3;

        for (int r = 0; r < 9; r++) {
          for (int c = 0; c < 9; c++) {
            if (r == targetRow && c == targetCol) continue;

            final isSameRow = r == targetRow;
            final isSameCol = c == targetCol;
            final isSameBlock =
                (r >= startBlockRow && r < startBlockRow + 3) &&
                (c >= startBlockCol && c < startBlockCol + 3);

            if (isSameRow || isSameCol || isSameBlock) {
              final neighbor = _board[r][c];
              if (neighbor.notes.contains(newValue)) {
                final cleanedNotes = Set<int>.from(neighbor.notes)
                  ..remove(newValue);
                changes.add(
                  _CellChange(
                    row: r,
                    col: c,
                    previousValue: neighbor.value,
                    previousNotes: neighbor.notes,
                    newValue: neighbor.value,
                    newNotes: cleanedNotes,
                  ),
                );
              }
            }
          }
        }
      }

      setState(() {
        for (final change in changes) {
          _board[change.row][change.col] = _board[change.row][change.col]
              .copyWith(value: change.newValue, notes: change.newNotes);
        }
      });
    }

    _history.add(
      _GameMove(
        changes: changes,
        selectedRow: targetRow,
        selectedCol: targetCol,
      ),
    );

    _checkGameCompletion();
  }

  void _onErase() {
    if (_selectedRow == null || _selectedCol == null) return;

    final targetRow = _selectedRow!;
    final targetCol = _selectedCol!;
    final cell = _board[targetRow][targetCol];

    if (cell.isOriginal) return;
    if (cell.isEmpty && cell.notes.isEmpty) return;

    final change = _CellChange(
      row: targetRow,
      col: targetCol,
      previousValue: cell.value,
      previousNotes: cell.notes,
      newValue: 0,
      newNotes: const {},
    );

    _history.add(
      _GameMove(
        changes: [change],
        selectedRow: targetRow,
        selectedCol: targetCol,
      ),
    );

    setState(() {
      _board[targetRow][targetCol] = cell.copyWith(value: 0, notes: const {});
    });

    _checkGameCompletion();
  }

  Future<void> _showClearAllConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tout effacer ?'),
          content: const Text(
            'Êtes-vous sûr de vouloir réinitialiser la grille ? Tous vos chiffres et notes saisis seront effacés.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Tout effacer'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      _clearAllBoard();
    }
  }

  void _clearAllBoard() {
    setState(() {
      _board = List.generate(9, (row) {
        return List.generate(9, (col) {
          final current = _board[row][col];
          if (current.isOriginal) return current;
          return current.copyWith(value: 0, notes: const {});
        });
      });
      _history.clear();
      _selectedRow = null;
      _selectedCol = null;
      _statusErrorMessage = null;
    });
  }

  bool get _canClearAll {
    for (final row in _board) {
      for (final cell in row) {
        if (!cell.isOriginal && (!cell.isEmpty || cell.notes.isNotEmpty)) {
          return true;
        }
      }
    }
    return false;
  }

  void _onUndo() {
    if (_history.isEmpty) return;

    final lastMove = _history.removeLast();

    setState(() {
      for (final change in lastMove.changes) {
        _board[change.row][change.col] = _board[change.row][change.col]
            .copyWith(value: change.oldValue, notes: change.oldNotes);
      }
      _selectedRow = lastMove.selectedRow;
      _selectedCol = lastMove.selectedCol;
    });

    _checkGameCompletion();
  }

  void _toggleNoteMode() {
    setState(() {
      _isNoteMode = !_isNoteMode;
    });
  }

  bool get _canEraseSelectedCell {
    if (_selectedRow == null || _selectedCol == null) return false;
    final cell = _board[_selectedRow!][_selectedCol!];
    return !cell.isOriginal && (!cell.isEmpty || cell.notes.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Sudoku',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SudokuBoard(
                  board: _board,
                  selectedRow: _selectedRow,
                  selectedCol: _selectedCol,
                  onCellTap: _onCellTap,
                  hasError: _hasConflict,
                ),
              ),

              if (_statusErrorMessage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _statusErrorMessage!,
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              GameActionBar(
                onClearAll: _showClearAllConfirmation,
                onUndo: _onUndo,
                onErase: _onErase,
                onToggleNote: _toggleNoteMode,
                isNoteMode: _isNoteMode,
                canClearAll: _canClearAll,
                canUndo: _history.isNotEmpty,
                canErase: _canEraseSelectedCell,
              ),

              NumberPad(
                onNumberSelected: _onNumberSelected,
                remainingCounts: _remainingCounts,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
