import 'package:flutter/material.dart';

/// Pavé numérique affichant les boutons 1 à 9 ainsi que le décompte restant sous chaque chiffre.
class NumberPad extends StatelessWidget {
  final ValueChanged<int> onNumberSelected;

  final Map<int, int> remainingCounts;

  const NumberPad({
    super.key,
    required this.onNumberSelected,
    required this.remainingCounts,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(9, (index) {
        final number = index + 1;
        final remaining = remainingCounts[number] ?? 0;
        final isCompleted = remaining <= 0;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: AspectRatio(
              aspectRatio: 0.65,
              child: Material(
                color: Colors.white,
                elevation: isCompleted ? 0 : 1,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: isCompleted ? null : () => onNumberSelected(number),
                  borderRadius: BorderRadius.circular(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$number',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? Colors.black26 : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isCompleted ? '✓' : '$remaining',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isCompleted ? Colors.green.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
