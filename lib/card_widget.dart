import 'package:flutter/material.dart';
import 'package:test_3_1/card_model.dart';

class CardWidget extends StatelessWidget {
  final CardModel card;
  final bool isSelected;
  final bool isMatched;
  final VoidCallback onTap;
  final bool isEnabled;

  const CardWidget({
    Key? key,
    required this.card,
    required this.isSelected,
    required this.isMatched,
    required this.onTap,
    required this.isEnabled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color cardColor = Colors.grey.shade200;
    if (isMatched || isSelected) {
      cardColor = card.color == 'blue' ? Colors.blue : Colors.red;
    }

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(8),
          border: isMatched || isSelected
              ? Border.all(color: Colors.transparent)
              : Border.all(color: Colors.grey.shade700, width: 1.5),
        ),
      ),
    );
  }
}
