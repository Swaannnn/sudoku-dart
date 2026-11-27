import 'package:flutter/material.dart';

class GameActionBar extends StatelessWidget {
  final VoidCallback? onClearAll;
  final VoidCallback? onUndo;
  final VoidCallback? onErase;
  final VoidCallback onToggleNote;
  final bool isNoteMode;
  final bool canUndo;
  final bool canErase;
  final bool canClearAll;

  const GameActionBar({
    super.key,
    required this.onClearAll,
    required this.onUndo,
    required this.onErase,
    required this.onToggleNote,
    required this.isNoteMode,
    this.canUndo = false,
    this.canErase = false,
    this.canClearAll = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionButton(
          icon: Icons.restart_alt,
          label: 'Tout effacer',
          onTap: canClearAll ? onClearAll : null,
          isEnabled: canClearAll,
        ),

        _ActionButton(
          icon: Icons.undo,
          label: 'Annuler',
          onTap: canUndo ? onUndo : null,
          isEnabled: canUndo,
        ),

        _ActionButton(
          icon: Icons.backspace_outlined,
          label: 'Effacer',
          onTap: canErase ? onErase : null,
          isEnabled: canErase,
        ),

        _ActionButton(
          icon: Icons.edit_outlined,
          label: 'Notes',
          onTap: onToggleNote,
          isEnabled: true,
          isActive: isNoteMode,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isEnabled;
  final bool isActive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isEnabled = true,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isActive
        ? Colors.blue.shade700
        : isEnabled
            ? Colors.black87
            : Colors.black26;

    final bgColor = isActive ? Colors.blue.shade50 : Colors.transparent;
    final borderColor = isActive ? Colors.blue.shade700 : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
