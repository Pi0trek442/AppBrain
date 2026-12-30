import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStats {
  final int bestScore;
  final int plays;
  final int lastScore;
  final String? lastSavedState;

  const GameStats({
    this.bestScore = 0,
    this.plays = 0,
    this.lastScore = 0,
    this.lastSavedState,
  });

  Map<String, dynamic> toJson() => {
        'bestScore': bestScore,
        'plays': plays,
        'lastScore': lastScore,
        'lastSavedState': lastSavedState,
      };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
        bestScore: json['bestScore'] ?? 0,
        plays: json['plays'] ?? 0,
        lastScore: json['lastScore'] ?? 0,
        lastSavedState: json['lastSavedState'],
      );
}

class StorageService {
  static const String _prefix = 'memolab_stats_';
  static const String _recentPrefix = 'memolab_recent_';

  static Future<GameStats> loadStats(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$gameId');
    if (raw == null) return const GameStats();
    try {
      return GameStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GameStats();
    }
  }

  static Future<GameStats> recordScore(String gameId, int score,
      {bool lowerIsBetter = false}) async {
    final current = await loadStats(gameId);
    final isNewBest = current.plays == 0
        ? true
        : (lowerIsBetter ? score < current.bestScore : score > current.bestScore);
    final updated = GameStats(
      bestScore: isNewBest ? score : current.bestScore,
      plays: current.plays + 1,
      lastScore: score,
      lastSavedState: null,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$gameId', jsonEncode(updated.toJson()));
    return updated;
  }

  static Future<List<String>> loadRecent(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('$_recentPrefix$key') ?? <String>[];
  }

  static Future<void> pushRecent(String key, List<String> items,
      {int maxKeep = 60}) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('$_recentPrefix$key') ?? <String>[];
    final combined = [...items, ...existing];
    final deduped = <String>[];
    for (final item in combined) {
      if (!deduped.contains(item)) deduped.add(item);
      if (deduped.length >= maxKeep) break;
    }
    await prefs.setStringList('$_recentPrefix$key', deduped);
  }

  static Future<void> saveState(String gameId, Map<String, dynamic> state) async {
    final current = await loadStats(gameId);
    final updated = GameStats(
      bestScore: current.bestScore,
      plays: current.plays,
      lastScore: current.lastScore,
      lastSavedState: jsonEncode(state),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$gameId', jsonEncode(updated.toJson()));
  }

  static Future<void> resetGame(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$gameId');
    await prefs.remove('$_recentPrefix$gameId');
  }

  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith(_prefix) || k.startsWith(_recentPrefix))
        .toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
  }
}
