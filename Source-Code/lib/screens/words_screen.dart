import 'package:material_ui/material_ui.dart';

import '../data/word_bank.dart';
import '../models/spelling_word.dart';
import '../widgets/word_tile.dart';

class WordsScreen extends StatefulWidget {
  const WordsScreen({
    super.key,
    required this.masteredWords,
  });

  final Set<String> masteredWords;

  @override
  State<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends State<WordsScreen> {
  String _query = '';
  Difficulty? _filter;

  void _showWordDetails(SpellingWord word) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                word.word,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${word.phonetic} • ${word.difficulty.label} • ${word.category}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                word.definition,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Text(
                'Example:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text('"${word.exampleSentence}"'),
              const SizedBox(height: 12),
              Text(
                'Spelling Tip:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(word.hint),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = WordBank.byDifficulty(_filter).where((w) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return w.word.toLowerCase().contains(q) ||
          w.definition.toLowerCase().contains(q) ||
          w.category.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Bank'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search words, definitions, or categories...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                for (final diff in Difficulty.values) ...[
                  FilterChip(
                    label: Text(diff.label),
                    selected: _filter == diff,
                    onSelected: (_) => setState(() => _filter = diff),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No matching words found.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final word = filtered[index];
                      return WordTile(
                        word: word,
                        isMastered: widget.masteredWords.contains(word.word.toLowerCase()),
                        onTap: () => _showWordDetails(word),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
