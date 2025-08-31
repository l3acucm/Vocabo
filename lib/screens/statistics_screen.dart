import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/flashcard_set.dart';
import '../models/flashcard.dart';

class StatisticsScreen extends StatefulWidget {
  final FlashcardSet set;

  const StatisticsScreen({
    super.key,
    required this.set,
  });

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  Map<String, dynamic>? _statistics;
  List<Flashcard> _problemWords = [];
  List<Flashcard> _masteredWords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final stats = await _dbHelper.getSetStatistics(widget.set.id!);
      final problemWords = await _dbHelper.getProblemWords(widget.set.id!);
      final allFlashcards = await _dbHelper.getFlashcards(widget.set.id!);
      
      final masteredWords = allFlashcards
          .where((card) => 
              card.correctAnswers > 3 && 
              card.errorRate < 0.2 && 
              (card.correctAnswers + card.incorrectAnswers) > 5)
          .toList();

      setState(() {
        _statistics = stats;
        _problemWords = problemWords;
        _masteredWords = masteredWords;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.set.name} - Statistics'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _statistics == null
              ? const Center(child: Text('Error loading statistics'))
              : RefreshIndicator(
                  onRefresh: _loadStatistics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildOverviewCard(),
                        const SizedBox(height: 16),
                        _buildProgressCard(),
                        const SizedBox(height: 16),
                        _buildProblemWordsCard(),
                        const SizedBox(height: 16),
                        _buildMasteredWordsCard(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildOverviewCard() {
    final totalCards = _statistics!['total_cards'] as int;
    final totalCorrect = _statistics!['total_correct'] as int;
    final totalIncorrect = _statistics!['total_incorrect'] as int;
    final totalAnswers = totalCorrect + totalIncorrect;
    
    final accuracy = totalAnswers > 0 
        ? (totalCorrect / totalAnswers * 100).round()
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('Total Cards', totalCards.toString()),
                ),
                Expanded(
                  child: _buildStatItem('Questions Answered', totalAnswers.toString()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('Correct', totalCorrect.toString(), Colors.green),
                ),
                Expanded(
                  child: _buildStatItem('Incorrect', totalIncorrect.toString(), Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildStatItem('Overall Accuracy', '$accuracy%', 
                accuracy >= 80 ? Colors.green : 
                accuracy >= 60 ? Colors.orange : Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    final totalCards = _statistics!['total_cards'] as int;
    final averageWeight = (_statistics!['avg_weight'] as double).toStringAsFixed(1);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.trending_up, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('Mastered Words', _masteredWords.length.toString(), Colors.green),
                ),
                Expanded(
                  child: _buildStatItem('Problem Words', _problemWords.length.toString(), Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('Average Difficulty', averageWeight),
                ),
                Expanded(
                  child: _buildStatItem('Progress', 
                      '${(((_masteredWords.length / totalCards) * 100).round())}%', 
                      Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProblemWordsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: Colors.red),
                const SizedBox(width: 8),
                const Text(
                  'Problem Words',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_problemWords.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_problemWords.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No problem words! Keep studying to identify areas for improvement.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...(_problemWords.take(5).map((card) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.term,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Error rate: ${(card.errorRate * 100).round()}%',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${card.incorrectAnswers}/${card.correctAnswers + card.incorrectAnswers}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )).toList()),
            if (_problemWords.length > 5)
              Center(
                child: Text(
                  'and ${_problemWords.length - 5} more...',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasteredWordsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Mastered Words',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_masteredWords.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_masteredWords.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No mastered words yet. Keep practicing to master your flashcards!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...(_masteredWords.take(5).map((card) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.term,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Success rate: ${((1 - card.errorRate) * 100).round()}%',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${card.correctAnswers}/${card.correctAnswers + card.incorrectAnswers}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )).toList()),
            if (_masteredWords.length > 5)
              Center(
                child: Text(
                  'and ${_masteredWords.length - 5} more...',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, [Color? valueColor]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}