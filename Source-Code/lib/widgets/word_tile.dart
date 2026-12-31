import 'package:material_ui/material_ui.dart';

import '../models/spelling_word.dart';
import '../theme/app_theme.dart';

class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.word,
    required this.isMastered,
    required this.onTap,
  });

  final SpellingWord word;
  final bool isMastered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final difficultyColor = switch (word.difficulty) {
      Difficulty.easy => AppTheme.success,
      Difficulty.medium => AppTheme.warning,
      Difficulty.hard => AppTheme.error,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: isMastered
              ? AppTheme.success.withValues(alpha: 0.15)
              : scheme.primaryContainer,
          child: Icon(
            isMastered ? Icons.check_rounded : Icons.spellcheck_rounded,
            color: isMastered ? AppTheme.success : scheme.primary,
          ),
        ),
        title: Text(
          word.word,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Text(
          '${word.phonetic} • ${word.category}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: difficultyColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            word.difficulty.label,
            style: TextStyle(
              color: difficultyColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
