import 'package:flutter/material.dart';
import 'package:test_3_1/card_model.dart';
import 'package:test_3_1/card_widget.dart';

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<CardModel> cards;
  List<int> selectedIndexes = [];
  List<int> matchedIndexes = [];
  int errorCount = 0;
  final int maxErrors = 1;
  bool gameOver = false;
  bool gameWon = false;
  String message = '';
  bool isWaiting = false;

  @override
  void initState() {
    super.initState();
    _initCards();
  }

  void _initCards() {
    cards = [
      CardModel(color: 'blue'),
      CardModel(color: 'red'),
      CardModel(color: 'blue'),
      CardModel(color: 'red'),
    ]..shuffle();
  }

  Future<void> _checkPair() async {
    final firstIndex = selectedIndexes[0];
    final secondIndex = selectedIndexes[1];
    final firstColor = cards[firstIndex].color;
    final secondColor = cards[secondIndex].color;

    if (firstColor == secondColor) {
      setState(() {
        matchedIndexes.addAll(selectedIndexes);
        selectedIndexes.clear();
        message = '✅ Успешно';

        if (matchedIndexes.length == cards.length) {
          gameWon = true;
          message = '🎉 Поздравляем! Все пары найдены!';
        }
      });
    } else {
      setState(() {
        errorCount++;
        message = '❌ Не совпадает! Осталась ${maxErrors - errorCount} попытка.';
      });

      if (errorCount > maxErrors) {
        setState(() {
          gameOver = true;
          message = '❌ У вас не осталось попыток';
        });
      } else {
        setState(() => isWaiting = true);
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          selectedIndexes.clear();
          isWaiting = false;
        });
      }
    }
  }

  void _onCardTap(int index) {
    if (gameOver || gameWon || isWaiting) return;
    if (matchedIndexes.contains(index) || selectedIndexes.contains(index))
      return;

    setState(() {
      selectedIndexes.add(index);
    });

    if (selectedIndexes.length == 2) {
      _checkPair();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Найти пару 🎯'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Нажми на два прямоугольника одного цвета'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 248, 248, 248),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.grey, width: 1),
              ),
              child: Text(
                'Ошибок: $errorCount / $maxErrors',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                ),
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  final card = cards[index];
                  final isSelected = selectedIndexes.contains(index);
                  final isMatched = matchedIndexes.contains(index);
                  final isEnabled =
                      !gameOver &&
                      !gameWon &&
                      !isWaiting &&
                      !isMatched &&
                      !isSelected;

                  return CardWidget(
                    card: card,
                    isSelected: isSelected,
                    isMatched: isMatched,
                    onTap: () => _onCardTap(index),
                    isEnabled: isEnabled,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (message.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.grey, width: 1),
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: message.contains('❌') ? Colors.red : Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
