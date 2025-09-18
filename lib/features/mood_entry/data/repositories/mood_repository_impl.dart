import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/date_utils.dart' as CustomDateUtils;
import '../../../../shared/services/hive_service.dart';
import '../models/mood_entry.dart';
import '../../domain/repositories/mood_repository.dart';

/// 무드 엔트리 Repository 구현체
/// Hive를 사용한 로컬 저장소 구현
class MoodRepositoryImpl implements MoodRepository {
  final Box<MoodEntry> _box = HiveService.moodEntriesBox;
  final Uuid _uuid = const Uuid();

  @override
  Future<MoodEntry?> getMoodEntryById(String id) async {
    try {
      return _box.get(id);
    } catch (e) {
      throw Exception('Failed to get mood entry: $e');
    }
  }

  @override
  Future<MoodEntry?> getMoodEntryByDate(DateTime date) async {
    try {
      final startOfDay = CustomDateUtils.DateUtils.startOfDay(date);
      final endOfDay = CustomDateUtils.DateUtils.endOfDay(date);

      for (final entry in _box.values) {
        if (entry.createdAt.isAfter(startOfDay) &&
            entry.createdAt.isBefore(endOfDay)) {
          return entry;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get mood entry by date: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getAllMoodEntries() async {
    try {
      final entries = _box.values.toList();
      // 날짜순 정렬 (최신순)
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } catch (e) {
      throw Exception('Failed to get all mood entries: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getMoodEntriesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final entries = <MoodEntry>[];

      for (final entry in _box.values) {
        if (entry.createdAt.isAfter(startDate) &&
            entry.createdAt.isBefore(endDate)) {
          entries.add(entry);
        }
      }

      // 날짜순 정렬 (최신순)
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } catch (e) {
      throw Exception('Failed to get mood entries by date range: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getMoodEntriesByMonth(int year, int month) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1);
      return await getMoodEntriesByDateRange(startDate, endDate);
    } catch (e) {
      throw Exception('Failed to get mood entries by month: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getMoodEntriesByWeek(DateTime weekStart) async {
    try {
      final endDate = weekStart.add(const Duration(days: 7));
      return await getMoodEntriesByDateRange(weekStart, endDate);
    } catch (e) {
      throw Exception('Failed to get mood entries by week: $e');
    }
  }

  @override
  Future<MoodEntry> saveMoodEntry(MoodEntry entry) async {
    try {
      final entryToSave = entry.copyWith(
        id: entry.id.isEmpty ? _uuid.v4() : entry.id,
        updatedAt: DateTime.now(),
      );

      await _box.put(entryToSave.id, entryToSave);
      return entryToSave;
    } catch (e) {
      throw Exception('Failed to save mood entry: $e');
    }
  }

  @override
  Future<MoodEntry> updateMoodEntry(MoodEntry entry) async {
    try {
      final updatedEntry = entry.copyWith(updatedAt: DateTime.now());
      await _box.put(updatedEntry.id, updatedEntry);
      return updatedEntry;
    } catch (e) {
      throw Exception('Failed to update mood entry: $e');
    }
  }

  @override
  Future<void> deleteMoodEntry(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw Exception('Failed to delete mood entry: $e');
    }
  }

  @override
  Future<void> deleteMoodEntryByDate(DateTime date) async {
    try {
      final entry = await getMoodEntryByDate(date);
      if (entry != null) {
        await deleteMoodEntry(entry.id);
      }
    } catch (e) {
      throw Exception('Failed to delete mood entry by date: $e');
    }
  }

  @override
  Future<void> deleteAllMoodEntries() async {
    try {
      await _box.clear();
    } catch (e) {
      throw Exception('Failed to delete all mood entries: $e');
    }
  }

  @override
  Future<List<MoodEntry>> getUnsyncedMoodEntries() async {
    try {
      return _box.values.where((entry) => !entry.isSynced).toList();
    } catch (e) {
      throw Exception('Failed to get unsynced mood entries: $e');
    }
  }

  @override
  Future<void> markAsSynced(String id) async {
    try {
      final entry = await getMoodEntryById(id);
      if (entry != null) {
        final syncedEntry = entry.copyWith(isSynced: true);
        await _box.put(id, syncedEntry);
      }
    } catch (e) {
      throw Exception('Failed to mark entry as synced: $e');
    }
  }

  @override
  Future<int> getMoodEntryCount() async {
    try {
      return _box.length;
    } catch (e) {
      throw Exception('Failed to get mood entry count: $e');
    }
  }

  @override
  Future<int> getMoodEntryCountByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final entries = await getMoodEntriesByDateRange(startDate, endDate);
      return entries.length;
    } catch (e) {
      throw Exception('Failed to get mood entry count by date range: $e');
    }
  }

  @override
  Future<MoodStatistics> getMoodStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      List<MoodEntry> entries;

      if (startDate != null && endDate != null) {
        entries = await getMoodEntriesByDateRange(startDate, endDate);
      } else {
        entries = await getAllMoodEntries();
      }

      if (entries.isEmpty) {
        return const MoodStatistics(
          totalEntries: 0,
          averageMood: 0.0,
          moodDistribution: {},
          currentStreak: 0,
          longestStreak: 0,
          topTags: [],
        );
      }

      // 통계 계산
      final totalEntries = entries.length;
      final averageMood =
          entries.map((e) => e.moodLevel).reduce((a, b) => a + b) /
          totalEntries;

      final moodDistribution = <int, int>{};
      for (final entry in entries) {
        moodDistribution[entry.moodLevel] =
            (moodDistribution[entry.moodLevel] ?? 0) + 1;
      }

      final currentStreak = _calculateCurrentStreak(entries);
      final longestStreak = _calculateLongestStreak(entries);

      // 태그 통계
      final allTags = <String>[];
      for (final entry in entries) {
        allTags.addAll(entry.tags);
      }

      final tagCounts = <String, int>{};
      for (final tag in allTags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }

      final topTags = tagCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topTagsList = topTags.take(5).map((e) => e.key).toList();

      // 첫 번째와 마지막 엔트리 날짜
      final sortedEntries = entries
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final firstEntryDate = sortedEntries.isNotEmpty
          ? sortedEntries.first.createdAt
          : null;
      final lastEntryDate = sortedEntries.isNotEmpty
          ? sortedEntries.last.createdAt
          : null;

      return MoodStatistics(
        totalEntries: totalEntries,
        averageMood: averageMood,
        moodDistribution: moodDistribution,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        topTags: topTagsList,
        firstEntryDate: firstEntryDate,
        lastEntryDate: lastEntryDate,
      );
    } catch (e) {
      throw Exception('Failed to get mood statistics: $e');
    }
  }

  @override
  Future<List<MoodEntry>> searchMoodEntries({
    String? query,
    List<String>? tags,
    int? moodLevel,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      List<MoodEntry> entries = await getAllMoodEntries();

      // 날짜 필터
      if (startDate != null && endDate != null) {
        entries = entries
            .where(
              (entry) =>
                  entry.createdAt.isAfter(startDate) &&
                  entry.createdAt.isBefore(endDate),
            )
            .toList();
      }

      // 무드 레벨 필터
      if (moodLevel != null) {
        entries = entries
            .where((entry) => entry.moodLevel == moodLevel)
            .toList();
      }

      // 태그 필터
      if (tags != null && tags.isNotEmpty) {
        entries = entries
            .where((entry) => tags.any((tag) => entry.tags.contains(tag)))
            .toList();
      }

      // 텍스트 검색
      if (query != null && query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        entries = entries
            .where(
              (entry) =>
                  (entry.memo?.toLowerCase().contains(lowerQuery) ?? false) ||
                  entry.tags.any(
                    (tag) => tag.toLowerCase().contains(lowerQuery),
                  ),
            )
            .toList();
      }

      return entries;
    } catch (e) {
      throw Exception('Failed to search mood entries: $e');
    }
  }

  @override
  Future<void> syncMoodEntries() async {
    // TODO: Supabase와 동기화 로직 구현
    // 현재는 로컬 저장소만 사용
  }

  @override
  Future<void> backupMoodEntries() async {
    // TODO: 백업 로직 구현
    // 현재는 로컬 저장소만 사용
  }

  @override
  Future<void> restoreMoodEntries() async {
    // TODO: 복원 로직 구현
    // 현재는 로컬 저장소만 사용
  }

  /// 현재 연속 기록 계산
  int _calculateCurrentStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // 날짜순 정렬
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    int streak = 0;
    DateTime? lastDate;

    for (final entry in entries) {
      final entryDate = CustomDateUtils.DateUtils.startOfDay(entry.createdAt);

      if (lastDate == null) {
        lastDate = entryDate;
        streak = 1;
      } else {
        final daysDifference = lastDate.difference(entryDate).inDays;
        if (daysDifference == 1) {
          streak++;
          lastDate = entryDate;
        } else if (daysDifference > 1) {
          break;
        }
      }
    }

    return streak;
  }

  /// 최장 연속 기록 계산
  int _calculateLongestStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // 날짜순 정렬
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    int longestStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final entry in entries) {
      final entryDate = CustomDateUtils.DateUtils.startOfDay(entry.createdAt);

      if (lastDate == null) {
        lastDate = entryDate;
        currentStreak = 1;
      } else {
        final daysDifference = lastDate.difference(entryDate).inDays;
        if (daysDifference == 1) {
          currentStreak++;
          lastDate = entryDate;
        } else if (daysDifference > 1) {
          longestStreak = longestStreak > currentStreak
              ? longestStreak
              : currentStreak;
          currentStreak = 1;
          lastDate = entryDate;
        }
      }
    }

    return longestStreak > currentStreak ? longestStreak : currentStreak;
  }
}
