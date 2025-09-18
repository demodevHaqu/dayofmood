import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mood_entry.dart';
import '../../../../shared/services/hive_service.dart';
import 'mood_repository.dart';

/// Hive 기반 무드 엔트리 Repository 구현체
/// 실제 로컬 데이터베이스에 데이터를 저장
class HiveMoodRepository implements MoodRepository {
  /// Hive 박스 가져오기
  Box<MoodEntry> get _moodEntriesBox => HiveService.moodEntriesBox;

  /// ID로 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryById(String id) async {
    try {
      return _moodEntriesBox.get(id);
    } catch (e) {
      print('Error getting mood entry by id: $e');
      return null;
    }
  }

  /// 날짜로 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // 모든 엔트리를 조회하여 날짜 범위에 맞는 것 찾기
      for (final entry in _moodEntriesBox.values) {
        if (entry.createdAt.isAfter(startOfDay) &&
            entry.createdAt.isBefore(endOfDay)) {
          return entry;
        }
      }
      return null;
    } catch (e) {
      print('Error getting mood entry by date: $e');
      return null;
    }
  }

  /// 모든 무드 엔트리 조회 (최신순 정렬)
  Future<List<MoodEntry>> getAllMoodEntries() async {
    try {
      final entries = _moodEntriesBox.values.toList();
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } catch (e) {
      print('Error getting all mood entries: $e');
      return [];
    }
  }

  /// 무드 엔트리 저장
  Future<MoodEntry> saveMoodEntry(MoodEntry entry) async {
    try {
      final entryToSave = entry.copyWith(updatedAt: DateTime.now());

      await _moodEntriesBox.put(entryToSave.id, entryToSave);
      return entryToSave;
    } catch (e) {
      print('Error saving mood entry: $e');
      rethrow;
    }
  }

  /// 무드 엔트리 업데이트
  Future<MoodEntry> updateMoodEntry(MoodEntry entry) async {
    try {
      final updatedEntry = entry.copyWith(updatedAt: DateTime.now());
      await _moodEntriesBox.put(updatedEntry.id, updatedEntry);
      return updatedEntry;
    } catch (e) {
      print('Error updating mood entry: $e');
      rethrow;
    }
  }

  /// 무드 엔트리 삭제
  Future<void> deleteMoodEntry(String id) async {
    try {
      await _moodEntriesBox.delete(id);
    } catch (e) {
      print('Error deleting mood entry: $e');
      rethrow;
    }
  }

  /// 날짜로 무드 엔트리 삭제
  Future<void> deleteMoodEntryByDate(DateTime date) async {
    try {
      final entry = await getMoodEntryByDate(date);
      if (entry != null) {
        await deleteMoodEntry(entry.id);
      }
    } catch (e) {
      print('Error deleting mood entry by date: $e');
      rethrow;
    }
  }

  /// 무드 통계 조회
  Future<Map<String, dynamic>> getMoodStatistics() async {
    try {
      final entries = _moodEntriesBox.values.toList();

      if (entries.isEmpty) {
        return {
          'totalEntries': 0,
          'averageMood': 0.0,
          'moodDistribution': <int, int>{},
          'currentStreak': 0,
          'longestStreak': 0,
          'topTags': <String>[],
        };
      }

      final totalEntries = entries.length;
      final averageMood =
          entries.map((e) => e.moodLevel).reduce((a, b) => a + b) /
          totalEntries;

      // 무드 분포 계산
      final moodDistribution = <int, int>{};
      for (final entry in entries) {
        moodDistribution[entry.moodLevel] =
            (moodDistribution[entry.moodLevel] ?? 0) + 1;
      }

      // 연속 기록 계산
      final currentStreak = _calculateCurrentStreak(entries);
      final longestStreak = _calculateLongestStreak(entries);

      // 인기 태그 계산
      final tagCounts = <String, int>{};
      for (final entry in entries) {
        for (final tag in entry.tags) {
          tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
        }
      }
      final topTags = tagCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topTagsList = topTags.take(5).map((e) => e.key).toList();

      return {
        'totalEntries': totalEntries,
        'averageMood': averageMood,
        'moodDistribution': moodDistribution,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'topTags': topTagsList,
      };
    } catch (e) {
      print('Error getting mood statistics: $e');
      return {
        'totalEntries': 0,
        'averageMood': 0.0,
        'moodDistribution': <int, int>{},
        'currentStreak': 0,
        'longestStreak': 0,
        'topTags': <String>[],
      };
    }
  }

  /// 현재 연속 기록 계산
  int _calculateCurrentStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // 날짜별로 그룹화
    final entriesByDate = <String, MoodEntry>{};
    for (final entry in entries) {
      final dateKey = _getDateKey(entry.createdAt);
      entriesByDate[dateKey] = entry;
    }

    // 날짜순 정렬
    final sortedDates = entriesByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    final today = DateTime.now();

    // 오늘부터 역순으로 연속 기록 확인
    for (int i = 0; i < sortedDates.length; i++) {
      final currentDate = DateTime.parse(sortedDates[i]);
      final expectedDate = today.subtract(Duration(days: i));

      if (_getDateKey(currentDate) == _getDateKey(expectedDate)) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  /// 최장 연속 기록 계산
  int _calculateLongestStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // 날짜별로 그룹화
    final entriesByDate = <String, MoodEntry>{};
    for (final entry in entries) {
      final dateKey = _getDateKey(entry.createdAt);
      entriesByDate[dateKey] = entry;
    }

    // 날짜순 정렬
    final sortedDates = entriesByDate.keys.toList()..sort();

    int maxStreak = 0;
    int currentStreak = 1;

    for (int i = 1; i < sortedDates.length; i++) {
      final prevDate = DateTime.parse(sortedDates[i - 1]);
      final currentDate = DateTime.parse(sortedDates[i]);

      if (currentDate.difference(prevDate).inDays == 1) {
        currentStreak++;
      } else {
        maxStreak = maxStreak > currentStreak ? maxStreak : currentStreak;
        currentStreak = 1;
      }
    }

    return maxStreak > currentStreak ? maxStreak : currentStreak;
  }

  /// 날짜 키 생성 (YYYY-MM-DD 형식)
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 동기화 대기 중인 엔트리 조회
  Future<List<MoodEntry>> getPendingSyncEntries() async {
    try {
      return _moodEntriesBox.values.where((entry) => !entry.isSynced).toList();
    } catch (e) {
      print('Error getting pending sync entries: $e');
      return [];
    }
  }

  /// 엔트리 동기화 상태 업데이트
  Future<void> markAsSynced(String id) async {
    try {
      final entry = await getMoodEntryById(id);
      if (entry != null) {
        final syncedEntry = entry.copyWith(isSynced: true);
        await _moodEntriesBox.put(id, syncedEntry);
      }
    } catch (e) {
      print('Error marking entry as synced: $e');
      rethrow;
    }
  }

  /// 모든 데이터 삭제 (개발/테스트용)
  Future<void> clearAllData() async {
    try {
      await _moodEntriesBox.clear();
    } catch (e) {
      print('Error clearing all data: $e');
      rethrow;
    }
  }

  /// 데이터베이스 크기 조회
  int get dataCount => _moodEntriesBox.length;
}

/// Hive 무드 Repository Provider
final hiveMoodRepositoryProvider = Provider<HiveMoodRepository>((ref) {
  return HiveMoodRepository();
});
