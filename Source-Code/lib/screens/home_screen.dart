import 'package:material_ui/material_ui.dart';

import '../data/word_bank.dart';
import '../models/spelling_word.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.history,
    required this.masteredWords,
    required this.streak,
    required this.todayCount,
    required this.onStartPractice,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final List<PracticeRecord> history;
  final Set<String> masteredWords;
  final int streak;
  final int todayCount;
  final void Function(Difficulty? difficulty) onStartPractice;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  static const int dailyGoal = 10;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalAttempts = history.length;
    final correctCount = history.where((r) => r.isCorrect).length;
    final accuracy = totalAttempts == 0
        ? 0
        : ((correctCount / totalAttempts) * 100).round();
    final progress = (todayCount / dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Spellora',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: onToggleTheme,
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primary,
                  scheme.tertiary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Goal',
                  style: TextStyle(
                    color: scheme.onPrimary.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$todayCount / $dailyGoal words practiced',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: scheme.onPrimary.withValues(alpha: 0.25),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.onPrimary,
                    foregroundColor: scheme.primary,
                  ),
                  onPressed: () => onStartPractice(null),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start Practice'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              StatCard(
                label: 'Day Streak',
                value: '$streak',
                icon: Icons.local_fire_department_rounded,
                accentColor: AppTheme.warning,
              ),
              StatCard(
                label: 'Accuracy',
                value: '$accuracy%',
                icon: Icons.track_changes_rounded,
                accentColor: AppTheme.success,
              ),
              StatCard(
                label: 'Mastered',
                value: '${masteredWords.length}/${WordBank.words.length}',
                icon: Icons.verified_rounded,
                accentColor: scheme.primary,
              ),
              StatCard(
                label: 'Total Attempts',
                value: '$totalAttempts',
                icon: Icons.history_rounded,
                accentColor: scheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 24),

          Text(
            'Practice by Level',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),

          _DifficultyCard(
            title: 'Easy',
            subtitle: 'Everyday words & common spelling rules',
            count: WordBank.byDifficulty(Difficulty.easy).length,
            color: AppTheme.success,
            icon: Icons.spa_outlined,
            onTap: () => onStartPractice(Difficulty.easy),
          ),
          const SizedBox(height: 10),
          _DifficultyCard(
            title: 'Medium',
            subtitle: 'Frequently misspelled & academic words',
            count: WordBank.byDifficulty(Difficulty.medium).length,
            color: AppTheme.warning,
            icon: Icons.bolt_outlined,
            onTap: () => onStartPractice(Difficulty.medium),
          ),
          const SizedBox(height: 10),
          _DifficultyCard(
            title: 'Hard',
            subtitle: 'Advanced vocabulary & spelling bee words',
            count: WordBank.byDifficulty(Difficulty.hard).length,
            color: AppTheme.error,
            icon: Icons.workspace_premium_outlined,
            onTap: () => onStartPractice(Difficulty.hard),
          ),
        ],
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: Text(
          '$count words',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
