import 'package:flutter/material.dart';
import 'dart:math';
import '../database/database_helper.dart';
import '../models/flashcard_set.dart';
import '../models/flashcard.dart';

class TestScreen extends StatefulWidget {
  final FlashcardSet set;

  const TestScreen({
    super.key,
    required this.set,
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Random _random = Random();
  
  List<Flashcard> _allFlashcards = [];
  List<Flashcard> _studyQueue = [];
  Flashcard? _currentCard;
  List<String> _currentOptions = [];
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;
  bool _isLoading = true;
  int _questionsAnswered = 0;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    try {
      final flashcards = await _dbHelper.getFlashcards(widget.set.id!);
      if (flashcards.isEmpty) {
        if (mounted) {
          Navigator.pop(context);
        }
        return;
      }
      
      setState(() {
        _allFlashcards = flashcards;
        _studyQueue = _generateStudyQueue();
        _isLoading = false;
      });
      
      _loadNextQuestion();
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  List<Flashcard> _generateStudyQueue() {
    final queue = <Flashcard>[];
    final totalCards = _allFlashcards.length;
    
    for (final card in _allFlashcards) {
      int repetitions = _calculateRepetitions(card);
      for (int i = 0; i < repetitions; i++) {
        queue.add(card);
      }
    }
    
    queue.shuffle(_random);
    
    if (queue.length > totalCards * 10) {
      return queue.sublist(0, totalCards * 10);
    }
    
    return queue;
  }

  int _calculateRepetitions(Flashcard card) {
    final baseRepetitions = 1;
    final weightMultiplier = (card.weight * 2).round();
    final errorRateMultiplier = (card.errorRate * 3).round();
    
    final totalAnswers = card.correctAnswers + card.incorrectAnswers;
    if (totalAnswers == 0) {
      return baseRepetitions + 1;
    }
    
    final repetitions = baseRepetitions + weightMultiplier + errorRateMultiplier;
    return repetitions.clamp(1, 8);
  }

  void _loadNextQuestion() {
    if (_studyQueue.isEmpty) {
      _showTestComplete();
      return;
    }
    
    final nextCard = _studyQueue.removeAt(0);
    setState(() {
      _currentCard = nextCard;
      _currentOptions = _generateOptions(nextCard);
      _selectedAnswer = null;
      _showResult = false;
    });
  }

  List<String> _generateOptions(Flashcard correctCard) {
    final options = <String>[correctCard.definition];
    
    final otherCards = _allFlashcards
        .where((card) => card.id != correctCard.id)
        .toList();
    otherCards.shuffle(_random);
    
    for (int i = 0; i < 3 && i < otherCards.length; i++) {
      options.add(otherCards[i].definition);
    }
    
    while (options.length < 4) {
      options.add('Option ${options.length}');
    }
    
    options.shuffle(_random);
    return options;
  }

  void _selectAnswer(String answer) {
    if (_showResult) return;
    
    setState(() {
      _selectedAnswer = answer;
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null || _showResult) return;
    
    final isCorrect = _selectedAnswer == _currentCard!.definition;
    
    setState(() {
      _isCorrect = isCorrect;
      _showResult = true;
      _questionsAnswered++;
      if (isCorrect) _correctAnswers++;
    });
    
    _updateCardStats(isCorrect);
  }

  Future<void> _updateCardStats(bool isCorrect) async {
    final card = _currentCard!;
    
    double newWeight = card.weight;
    if (isCorrect) {
      newWeight = (card.weight * 0.8).clamp(0.1, 10.0);
    } else {
      newWeight = (card.weight * 1.5).clamp(0.1, 10.0);
    }
    
    final updatedCard = card.copyWith(
      weight: newWeight,
      correctAnswers: isCorrect ? card.correctAnswers + 1 : card.correctAnswers,
      incorrectAnswers: isCorrect ? card.incorrectAnswers : card.incorrectAnswers + 1,
      lastStudied: DateTime.now(),
    );
    
    await _dbHelper.updateFlashcard(updatedCard);
    
    final index = _allFlashcards.indexWhere((c) => c.id == card.id);
    if (index >= 0) {
      _allFlashcards[index] = updatedCard;
    }
    
    if (!isCorrect) {
      final additionalReps = _calculateRepetitions(updatedCard);
      for (int i = 0; i < additionalReps - 1; i++) {
        _studyQueue.add(updatedCard);
      }
      _studyQueue.shuffle(_random);
    }
  }

  void _showTestComplete() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final accuracy = _questionsAnswered > 0 
            ? (_correctAnswers / _questionsAnswered * 100).round()
            : 0;
        
        return AlertDialog(
          title: const Text('Test Complete!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                accuracy >= 80 ? Icons.star : Icons.thumb_up,
                size: 64,
                color: accuracy >= 80 ? Colors.amber : Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                'Questions Answered: $_questionsAnswered',
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                'Correct Answers: $_correctAnswers',
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                'Accuracy: $accuracy%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Finish'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _restartTest();
              },
              child: const Text('Restart'),
            ),
          ],
        );
      },
    );
  }

  void _restartTest() {
    setState(() {
      _studyQueue = _generateStudyQueue();
      _questionsAnswered = 0;
      _correctAnswers = 0;
    });
    _loadNextQuestion();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Test: ${widget.set.name}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                '$_correctAnswers/$_questionsAnswered',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: _currentCard == null
          ? const Center(child: Text('No more questions'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Define:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _currentCard!.term,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Choose the correct definition:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._currentOptions.asMap().entries.map((entry) {
                    final option = entry.value;
                    final isSelected = _selectedAnswer == option;
                    
                    Color? backgroundColor;
                    Color? textColor;
                    
                    if (_showResult) {
                      if (option == _currentCard!.definition) {
                        backgroundColor = Colors.green;
                        textColor = Colors.white;
                      } else if (isSelected) {
                        backgroundColor = Colors.red;
                        textColor = Colors.white;
                      }
                    } else if (isSelected) {
                      backgroundColor = Theme.of(context).primaryColor;
                      textColor = Colors.white;
                    }
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _showResult ? null : () => _selectAnswer(option),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: backgroundColor,
                            foregroundColor: textColor,
                            padding: const EdgeInsets.all(16.0),
                          ),
                          child: Text(
                            option,
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.left,
                          ),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  if (_showResult) ...[
                    Card(
                      color: _isCorrect ? Colors.green[50] : Colors.red[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              _isCorrect ? Icons.check_circle : Icons.cancel,
                              color: _isCorrect ? Colors.green : Colors.red,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                _isCorrect ? 'Correct!' : 'Incorrect',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _isCorrect ? Colors.green : Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loadNextQuestion,
                        child: const Text('Next Question'),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _selectedAnswer != null ? _submitAnswer : null,
                        child: const Text('Submit Answer'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}