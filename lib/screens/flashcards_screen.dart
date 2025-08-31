import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/flashcard_set.dart';
import '../models/flashcard.dart';
import 'test_screen.dart';
import 'statistics_screen.dart';

class FlashcardsScreen extends StatefulWidget {
  final FlashcardSet set;

  const FlashcardsScreen({
    super.key,
    required this.set,
  });

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Flashcard> _flashcards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final flashcards = await _dbHelper.getFlashcards(widget.set.id!);
      setState(() {
        _flashcards = flashcards;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showCreateEditFlashcardDialog([Flashcard? existingCard]) async {
    final termController = TextEditingController();
    final definitionController = TextEditingController();

    if (existingCard != null) {
      termController.text = existingCard.term;
      definitionController.text = existingCard.definition;
    }

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(existingCard == null ? 'Create Flashcard' : 'Edit Flashcard'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: termController,
                decoration: const InputDecoration(
                  labelText: 'Term',
                  hintText: 'Enter the term/question',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: definitionController,
                decoration: const InputDecoration(
                  labelText: 'Definition',
                  hintText: 'Enter the definition/answer',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(existingCard == null ? 'Create' : 'Save'),
              onPressed: () async {
                if (termController.text.trim().isNotEmpty &&
                    definitionController.text.trim().isNotEmpty) {
                  
                  if (existingCard == null) {
                    final flashcard = Flashcard(
                      term: termController.text.trim(),
                      definition: definitionController.text.trim(),
                      setId: widget.set.id!,
                    );
                    await _dbHelper.insertFlashcard(flashcard);
                  } else {
                    final updatedCard = existingCard.copyWith(
                      term: termController.text.trim(),
                      definition: definitionController.text.trim(),
                    );
                    await _dbHelper.updateFlashcard(updatedCard);
                  }
                  
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    _loadFlashcards();
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteFlashcard(Flashcard flashcard) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Flashcard'),
          content: Text('Are you sure you want to delete the flashcard "${flashcard.term}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () async {
                await _dbHelper.deleteFlashcard(flashcard.id!);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  _loadFlashcards();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.set.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_flashcards.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.quiz),
              tooltip: 'Start Test',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TestScreen(set: widget.set),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart),
              tooltip: 'Statistics',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StatisticsScreen(set: widget.set),
                  ),
                );
              },
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _flashcards.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.style,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No flashcards yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Create flashcards to start studying',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadFlashcards,
                  child: ListView.builder(
                    itemCount: _flashcards.length,
                    itemBuilder: (context, index) {
                      final flashcard = _flashcards[index];
                      return Card(
                        margin: const EdgeInsets.all(8.0),
                        child: ExpansionTile(
                          leading: Icon(
                            Icons.style,
                            color: flashcard.isProblemWord ? Colors.red : Colors.orange,
                            size: 32,
                          ),
                          title: Text(
                            flashcard.term,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: flashcard.isProblemWord
                              ? const Text(
                                  'Problem word',
                                  style: TextStyle(color: Colors.red),
                                )
                              : null,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Definition:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    flashcard.definition,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Correct: ${flashcard.correctAnswers} | Incorrect: ${flashcard.incorrectAnswers}',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit, size: 20),
                                            onPressed: () => _showCreateEditFlashcardDialog(flashcard),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                            onPressed: () => _deleteFlashcard(flashcard),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateEditFlashcardDialog(),
        tooltip: 'Create Flashcard',
        child: const Icon(Icons.add),
      ),
    );
  }
}