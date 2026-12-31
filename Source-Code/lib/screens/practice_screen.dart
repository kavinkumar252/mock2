import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/word_bank.dart';
import '../models/spelling_word.dart';
import '../theme/app_theme.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.selectedDifficulty,
    required this.onDifficultyChanged,
    required this.onAttemptRecorded,
  });

  final Difficulty? selectedDifficulty;
  final ValueChanged<Difficulty?> onDifficultyChanged;
  final Future<void> Function(PracticeRecord record) onAttemptRecorded;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _controller = TextEditingController();
  final _random = Random();

  late List<SpellingWord> _pool;
  int _currentIndex = 0;
  bool _showHint = false;
  bool _showLetterClue = false;
  bool _checked = false;
  bool _lastCorrect = false;
  int _sessionCorrect = 0;
  int _sessionTotal = 0;

  @override
  void initState() {
    super.initState();
    _resetPool();
  }

  @override
  void didUpdateWidget(covariant PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDifficulty != widget.selectedDifficulty) {
      _resetPool();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetPool() {
    _pool = List<SpellingWord>.from(WordBank.byDifficulty(widget.selectedDifficulty));
    _pool.shuffle(_random);
    _currentIndex = 0;
    _clearPromptState();
  }

  void _clearPromptState() {
    _controller.clear();
    _showHint = false;
    _showLetterClue = false;
    _checked = false;
    _lastCorrect = false;
  }

  SpellingWord get _currentWord => _pool[_currentIndex];

  Future<void> _checkAnswer() async {
    final input = _controller.text.trim();
    if (input.isEmpty || _checked) return;

    final isCorrect = input.toLowerCase() == _currentWord.word.toLowerCase();
    final record = PracticeRecord(
      word: _currentWord.word,
      userInput: input,
      isCorrect: isCorrect,
      difficulty: _currentWord.difficulty,
      timestamp: DateTime.now(),
    );

    setState(() {
      _checked = true;
      _lastCorrect = isCorrect;
      _sessionTotal++;
      if (isCorrect) _sessionCorrect++;
    });

    await widget.onAttemptRecorded(record);
  }

  void _nextWord() {
    setState(() {
      if (_currentIndex + 1 < _pool.length) {
        _currentIndex++;
      } else {
        _pool.shuffle(_random);
        _currentIndex = 0;
      }
      _clearPromptState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final word = _currentWord;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                label: Text('$_sessionCorrect / $_sessionTotal'),
                avatar: const Icon(Icons.star_rounded, size: 16),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Difficulty Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: widget.selectedDifficulty == null,
                  onSelected: (_) => widget.onDifficultyChanged(null),
                ),
                const SizedBox(width: 8),
                for (final diff in Difficulty.values) ...[
                  FilterChip(
                    label: Text(diff.label),
                    selected: widget.selectedDifficulty == diff,
                    onSelected: (_) => widget.onDifficultyChanged(diff),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Word Prompt Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(word.category),
                        visualDensity: VisualDensity.compact,
                      ),
                      Text(
                        '${word.word.length} letters',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    word.phonetic,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    word.definition,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '"${word.maskedSentence}"',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => setState(() => _showLetterClue = !_showLetterClue),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: Text(_showLetterClue ? 'Hide Clue' : 'Letter Clue'),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _showHint = !_showHint),
                        icon: const Icon(Icons.lightbulb_outline, size: 18),
                        label: Text(_showHint ? 'Hide Hint' : 'Spelling Tip'),
                      ),
                    ],
                  ),
                  if (_showLetterClue) ...[
                    const SizedBox(height: 8),
                    Text(
                      word.letterClue,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                  if (_showHint) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Tip: ${word.hint}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.warning,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Input Field
          TextField(
            controller: _controller,
            enabled: !_checked,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: (_) => _checkAnswer(),
            decoration: const InputDecoration(
              labelText: 'Type the spelling',
              hintText: 'Enter the English word...',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 16),

          // Feedback Banner
          if (_checked) ...[
            Card(
              color: (_lastCorrect ? AppTheme.success : AppTheme.error)
                  .withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _lastCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: _lastCorrect ? AppTheme.success : AppTheme.error,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _lastCorrect ? 'Correct!' : 'Not quite right',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _lastCorrect ? AppTheme.success : AppTheme.error,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _lastCorrect
                                ? 'Great job spelling "${word.word}".'
                                : 'Correct spelling: ${word.word}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _nextWord,
                  child: Text(_checked ? 'Next Word' : 'Skip'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _checked ? _nextWord : _checkAnswer,
                  icon: Icon(_checked ? Icons.arrow_forward_rounded : Icons.check_rounded),
                  label: Text(_checked ? 'Continue' : 'Check Spelling'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
