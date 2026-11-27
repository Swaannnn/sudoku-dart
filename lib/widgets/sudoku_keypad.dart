import 'package:flutter/material.dart';

class _KeyPad extends StatelessWidget {
  final int number;
  final int nbLeft;
  final VoidCallback onPressed;

  const _KeyPad({
    required this.number,
    required this.nbLeft,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF8FAFC),
          foregroundColor: const Color(0xFF10233F),
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFDCE5F0), width: 1),
          ),
        ),
        child: Column(
          children: [
            Text(
              number.toString(),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(
              nbLeft.toString(),
              style: TextStyle(
                fontSize: 16,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SudokuKeypad extends StatelessWidget {
  const SudokuKeypad({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        9,
        (index) => Expanded(
          child: _KeyPad(number: index + 1, nbLeft: 8, onPressed: () {}),
        ),
      ),
    );
  }
}
