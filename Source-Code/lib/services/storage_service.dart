import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/spelling_word.dart';

class StorageService {
  static const _historyKey = 'spellora_history_v1';
  static const _masteredKey = 'spellora_mastered_v1';
  static const _streakKey = 'spellora_streak_v1';
  static const _dailyCountKey = 'spellora_daily_count_v1';
  static const _dailyDateKey = 'spellora_daily_date_v1';

  Future<List<PracticeRecord>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PracticeRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Set<String>> loadMasteredWords() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_masteredKey) ?? const []).toSet();
  }

  Future<int> loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  Future<int> loadTodayCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayIso();
    final savedDate = prefs.getString(_dailyDateKey);
    if (savedDate != today) return 0;
    return prefs.getInt(_dailyCountKey) ?? 0;
  }

  Future<void> saveAttempt(PracticeRecord record) async {
    final prefs = await SharedPreferences.getInstance();

    final history = await loadHistory();
    history.insert(0, record);
    final trimmed = history.take(200).toList();
    await prefs.setString(
      _historyKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );

    if (record.isCorrect) {
      final mastered = await loadMasteredWords();
      mastered.add(record.word.toLowerCase());
      await prefs.setStringList(_masteredKey, mastered.toList());
    }

    final today = _todayIso();
    final savedDate = prefs.getString(_dailyDateKey);
    final todayCount = savedDate == today ? (prefs.getInt(_dailyCountKey) ?? 0) : 0;
    await prefs.setString(_dailyDateKey, today);
    await prefs.setInt(_dailyCountKey, todayCount + 1);

    final currentStreak = prefs.getInt(_streakKey) ?? 0;
    if (savedDate != today) {
      await prefs.setInt(_streakKey, currentStreak + 1);
    } else if (currentStreak == 0) {
      await prefs.setInt(_streakKey, 1);
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    await prefs.remove(_masteredKey);
    await prefs.remove(_streakKey);
    await prefs.remove(_dailyCountKey);
    await prefs.remove(_dailyDateKey);
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
