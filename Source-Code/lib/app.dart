import 'package:material_ui/material_ui.dart';

import 'models/spelling_word.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/words_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class SpelloraApp extends StatefulWidget {
  const SpelloraApp({super.key});

  @override
  State<SpelloraApp> createState() => _SpelloraAppState();
}

class _SpelloraAppState extends State<SpelloraApp> {
  final StorageService _storage = StorageService();

  ThemeMode _themeMode = ThemeMode.system;
  bool _showSplash = true;
  bool _showWelcome = true;
  int _selectedIndex = 0;
  Difficulty? _selectedDifficulty;

  List<PracticeRecord> _history = [];
  Set<String> _masteredWords = {};
  int _streak = 0;
  int _todayCount = 0;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final history = await _storage.loadHistory();
    final mastered = await _storage.loadMasteredWords();
    final streak = await _storage.loadStreak();
    final todayCount = await _storage.loadTodayCount();

    if (!mounted) return;
    setState(() {
      _history = history;
      _masteredWords = mastered;
      _streak = streak;
      _todayCount = todayCount;
    });
  }

  Future<void> _recordAttempt(PracticeRecord record) async {
    await _storage.saveAttempt(record);
    await _loadState();
  }

  Future<void> _clearHistory() async {
    await _storage.clearAll();
    await _loadState();
  }

  void _toggleTheme() {
    setState(() {
      final isDark = _themeMode == ThemeMode.dark;
      _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _startPractice(Difficulty? difficulty) {
    setState(() {
      _selectedDifficulty = difficulty;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;

    final destinations = <Widget>[
      HomeScreen(
        history: _history,
        masteredWords: _masteredWords,
        streak: _streak,
        todayCount: _todayCount,
        onStartPractice: _startPractice,
        onToggleTheme: _toggleTheme,
        isDarkMode: isDarkMode,
      ),
      PracticeScreen(
        selectedDifficulty: _selectedDifficulty,
        onDifficultyChanged: (diff) => setState(() => _selectedDifficulty = diff),
        onAttemptRecorded: _recordAttempt,
      ),
      WordsScreen(masteredWords: _masteredWords),
      ProgressScreen(
        history: _history,
        onClearHistory: _clearHistory,
      ),
    ];

    return MaterialApp(
      title: 'Spellora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onFinished: () => setState(() => _showSplash = false),
              )
            : _showWelcome
                ? WelcomeScreen(
                    key: const ValueKey('welcome'),
                    onGetStarted: () => setState(() => _showWelcome = false),
                    onLogin: (_) => setState(() => _showWelcome = false),
                  )
                : Scaffold(
                key: const ValueKey('main'),
                body: IndexedStack(index: _selectedIndex, children: destinations),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.spellcheck_outlined),
                      selectedIcon: Icon(Icons.spellcheck),
                      label: 'Practice',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: 'Words',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights),
                      label: 'Progress',
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
