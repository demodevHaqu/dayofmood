import '../../data/models/mood_entry.dart';
import '../../data/repositories/mood_repository_impl.dart';
import '../repositories/mood_repository.dart';
import '../usecases/mood_usecases.dart';

/// 무드 엔트리 UseCase 구현체
/// 비즈니스 로직을 담당하는 클래스들
class GetTodayMoodEntryImpl implements GetTodayMoodEntry {
  final MoodRepositoryImpl repository;

  const GetTodayMoodEntryImpl(this.repository);

  @override
  Future<MoodEntry?> call() async {
    final today = DateTime.now();
    return await repository.getMoodEntryByDate(today);
  }
}

class SaveMoodEntryImpl implements SaveMoodEntry {
  final MoodRepositoryImpl repository;

  const SaveMoodEntryImpl(this.repository);

  @override
  Future<MoodEntry> call({
    required int moodLevel,
    String? memo,
    List<String>? tags,
    String? userId,
  }) async {
    // 유효성 검사
    if (!MoodEntryValidator.isValidMoodLevel(moodLevel)) {
      throw ArgumentError('Invalid mood level: $moodLevel');
    }

    if (memo != null && !MoodEntryValidator.isValidMemo(memo)) {
      throw ArgumentError('Invalid memo: $memo');
    }

    if (tags != null && !MoodEntryValidator.isValidTags(tags)) {
      throw ArgumentError('Invalid tags: $tags');
    }

    // 오늘 이미 기록이 있는지 확인
    final today = DateTime.now();
    final existingEntry = await repository.getMoodEntryByDate(today);

    if (existingEntry != null) {
      // 기존 엔트리 업데이트
      final updatedEntry = existingEntry.copyWith(
        moodLevel: moodLevel,
        memo: memo,
        tags: tags ?? existingEntry.tags,
        updatedAt: DateTime.now(),
      );
      return await repository.updateMoodEntry(updatedEntry);
    } else {
      // 새로운 엔트리 생성
      final newEntry = MoodEntryFactory.create(
        moodLevel: moodLevel,
        memo: memo,
        tags: tags,
        userId: userId,
      );
      return await repository.saveMoodEntry(newEntry);
    }
  }
}

class UpdateMoodEntryImpl implements UpdateMoodEntry {
  final MoodRepositoryImpl repository;

  const UpdateMoodEntryImpl(this.repository);

  @override
  Future<MoodEntry> call({
    required String id,
    int? moodLevel,
    String? memo,
    List<String>? tags,
  }) async {
    final existingEntry = await repository.getMoodEntryById(id);
    if (existingEntry == null) {
      throw ArgumentError('Mood entry not found: $id');
    }

    // 유효성 검사
    if (moodLevel != null && !MoodEntryValidator.isValidMoodLevel(moodLevel)) {
      throw ArgumentError('Invalid mood level: $moodLevel');
    }

    if (memo != null && !MoodEntryValidator.isValidMemo(memo)) {
      throw ArgumentError('Invalid memo: $memo');
    }

    if (tags != null && !MoodEntryValidator.isValidTags(tags)) {
      throw ArgumentError('Invalid tags: $tags');
    }

    // 엔트리 업데이트
    final updatedEntry = existingEntry.copyWith(
      moodLevel: moodLevel ?? existingEntry.moodLevel,
      memo: memo ?? existingEntry.memo,
      tags: tags ?? existingEntry.tags,
      updatedAt: DateTime.now(),
    );

    return await repository.updateMoodEntry(updatedEntry);
  }
}

class DeleteMoodEntryImpl implements DeleteMoodEntry {
  final MoodRepositoryImpl repository;

  const DeleteMoodEntryImpl(this.repository);

  @override
  Future<void> call(String id) async {
    final existingEntry = await repository.getMoodEntryById(id);
    if (existingEntry == null) {
      throw ArgumentError('Mood entry not found: $id');
    }

    await repository.deleteMoodEntry(id);
  }
}

class DeleteMoodEntryByDateImpl implements DeleteMoodEntryByDate {
  final MoodRepositoryImpl repository;

  const DeleteMoodEntryByDateImpl(this.repository);

  @override
  Future<void> call(DateTime date) async {
    final existingEntry = await repository.getMoodEntryByDate(date);
    if (existingEntry == null) {
      throw ArgumentError('Mood entry not found for date: $date');
    }

    await repository.deleteMoodEntryByDate(date);
  }
}

class GetMoodEntriesImpl implements GetMoodEntries {
  final MoodRepositoryImpl repository;

  const GetMoodEntriesImpl(this.repository);

  @override
  Future<List<MoodEntry>> call({
    DateTime? startDate,
    DateTime? endDate,
    int? offset,
    int? limit,
  }) async {
    if (startDate != null && endDate != null) {
      final entries = await repository.getMoodEntriesByDateRange(
        startDate,
        endDate,
      );

      // 페이징 적용
      if (offset != null && limit != null) {
        final start = offset;
        final end = (start + limit).clamp(0, entries.length);
        return entries.sublist(start, end);
      }

      return entries;
    } else {
      final allEntries = await repository.getAllMoodEntries();

      // 페이징 적용
      if (offset != null && limit != null) {
        final start = offset;
        final end = (start + limit).clamp(0, allEntries.length);
        return allEntries.sublist(start, end);
      }

      return allEntries;
    }
  }
}

class GetMoodStatisticsImpl implements GetMoodStatistics {
  final MoodRepositoryImpl repository;

  const GetMoodStatisticsImpl(this.repository);

  @override
  Future<MoodStatistics> call({DateTime? startDate, DateTime? endDate}) async {
    return await repository.getMoodStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }
}

class SearchMoodEntriesImpl implements SearchMoodEntries {
  final MoodRepositoryImpl repository;

  const SearchMoodEntriesImpl(this.repository);

  @override
  Future<List<MoodEntry>> call({
    String? query,
    List<String>? tags,
    int? moodLevel,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return await repository.searchMoodEntries(
      query: query,
      tags: tags,
      moodLevel: moodLevel,
      startDate: startDate,
      endDate: endDate,
    );
  }
}

class SyncMoodEntriesImpl implements SyncMoodEntries {
  final MoodRepositoryImpl repository;

  const SyncMoodEntriesImpl(this.repository);

  @override
  Future<void> call() async {
    await repository.syncMoodEntries();
  }
}

class BackupMoodEntriesImpl implements BackupMoodEntries {
  final MoodRepositoryImpl repository;

  const BackupMoodEntriesImpl(this.repository);

  @override
  Future<void> call() async {
    await repository.backupMoodEntries();
  }
}

class RestoreMoodEntriesImpl implements RestoreMoodEntries {
  final MoodRepositoryImpl repository;

  const RestoreMoodEntriesImpl(this.repository);

  @override
  Future<void> call() async {
    await repository.restoreMoodEntries();
  }
}

class GetMoodStreakImpl implements GetMoodStreak {
  final MoodRepositoryImpl repository;

  const GetMoodStreakImpl(this.repository);

  @override
  Future<int> call() async {
    final statistics = await repository.getMoodStatistics();
    return statistics.currentStreak;
  }
}

class GetMoodEntriesByMonthImpl implements GetMoodEntriesByMonth {
  final MoodRepositoryImpl repository;

  const GetMoodEntriesByMonthImpl(this.repository);

  @override
  Future<List<MoodEntry>> call(int year, int month) async {
    return await repository.getMoodEntriesByMonth(year, month);
  }
}

class GetMoodEntriesByWeekImpl implements GetMoodEntriesByWeek {
  final MoodRepositoryImpl repository;

  const GetMoodEntriesByWeekImpl(this.repository);

  @override
  Future<List<MoodEntry>> call(DateTime weekStart) async {
    return await repository.getMoodEntriesByWeek(weekStart);
  }
}
