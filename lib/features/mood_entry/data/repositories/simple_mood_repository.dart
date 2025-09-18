import 'package:uuid/uuid.dart';
import '../models/mood_entry.dart';

/// 간단한 무드 엔트리 Repository 구현체
/// 메모리에 저장하는 임시 구현
class SimpleMoodRepository {
  final List<MoodEntry> _entries = [];
  final Uuid _uuid = const Uuid();

  Future<MoodEntry?> getMoodEntryById(String id) async {
    try {
      return _entries.firstWhere((entry) => entry.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<MoodEntry?> getMoodEntryByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      return _entries.firstWhere(
        (entry) =>
            entry.createdAt.isAfter(startOfDay) &&
            entry.createdAt.isBefore(endOfDay),
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<MoodEntry>> getAllMoodEntries() async {
    final entries = List<MoodEntry>.from(_entries);
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<MoodEntry> saveMoodEntry(MoodEntry entry) async {
    final entryToSave = entry.copyWith(
      id: entry.id.isEmpty ? _uuid.v4() : entry.id,
      updatedAt: DateTime.now(),
    );

    _entries.add(entryToSave);
    return entryToSave;
  }

  Future<MoodEntry> updateMoodEntry(MoodEntry entry) async {
    final updatedEntry = entry.copyWith(updatedAt: DateTime.now());
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = updatedEntry;
    }
    return updatedEntry;
  }

  Future<void> deleteMoodEntry(String id) async {
    _entries.removeWhere((entry) => entry.id == id);
  }

  Future<void> deleteMoodEntryByDate(DateTime date) async {
    final entry = await getMoodEntryByDate(date);
    if (entry != null) {
      await deleteMoodEntry(entry.id);
    }
  }

  Future<Map<String, dynamic>> getMoodStatistics() async {
    if (_entries.isEmpty) {
      return {
        'totalEntries': 0,
        'averageMood': 0.0,
        'moodDistribution': <int, int>{},
        'currentStreak': 0,
        'longestStreak': 0,
        'topTags': <String>[],
      };
    }

    final totalEntries = _entries.length;
    final averageMood =
        _entries.map((e) => e.moodLevel).reduce((a, b) => a + b) / totalEntries;

    return {
      'totalEntries': totalEntries,
      'averageMood': averageMood,
      'moodDistribution': <int, int>{},
      'currentStreak': 0,
      'longestStreak': 0,
      'topTags': <String>[],
    };
  }
}
