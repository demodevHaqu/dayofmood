import '../../data/models/mood_entry.dart';
import '../repositories/mood_repository.dart';

/// 무드 엔트리 관련 UseCase들
/// Clean Architecture의 Domain Layer에 위치
/// 비즈니스 로직을 캡슐화

/// 오늘의 무드 엔트리 조회 UseCase
class GetTodayMoodEntry {
  final MoodRepository repository;

  const GetTodayMoodEntry(this.repository);

  Future<MoodEntry?> call() async {
    final today = DateTime.now();
    return await repository.getMoodEntryByDate(today);
  }
}

/// 무드 엔트리 저장 UseCase
class SaveMoodEntry {
  final MoodRepository repository;

  const SaveMoodEntry(this.repository);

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
      final updatedEntry = MoodEntryFactory.update(
        existing: existingEntry,
        moodLevel: moodLevel,
        memo: memo,
        tags: tags,
      );
      return await repository.updateMoodEntry(updatedEntry);
    } else {
      // 새 엔트리 생성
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

/// 무드 엔트리 업데이트 UseCase
class UpdateMoodEntry {
  final MoodRepository repository;

  const UpdateMoodEntry(this.repository);

  Future<MoodEntry> call({
    required String id,
    int? moodLevel,
    String? memo,
    List<String>? tags,
  }) async {
    // 기존 엔트리 조회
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
    final updatedEntry = MoodEntryFactory.update(
      existing: existingEntry,
      moodLevel: moodLevel,
      memo: memo,
      tags: tags,
    );

    return await repository.updateMoodEntry(updatedEntry);
  }
}

/// 무드 엔트리 삭제 UseCase
class DeleteMoodEntry {
  final MoodRepository repository;

  const DeleteMoodEntry(this.repository);

  Future<void> call(String id) async {
    final existingEntry = await repository.getMoodEntryById(id);
    if (existingEntry == null) {
      throw ArgumentError('Mood entry not found: $id');
    }

    await repository.deleteMoodEntry(id);
  }
}

/// 특정 날짜의 무드 엔트리 삭제 UseCase
class DeleteMoodEntryByDate {
  final MoodRepository repository;

  const DeleteMoodEntryByDate(this.repository);

  Future<void> call(DateTime date) async {
    final existingEntry = await repository.getMoodEntryByDate(date);
    if (existingEntry == null) {
      throw ArgumentError('Mood entry not found for date: $date');
    }

    await repository.deleteMoodEntryByDate(date);
  }
}

/// 무드 엔트리 목록 조회 UseCase
class GetMoodEntries {
  final MoodRepository repository;

  const GetMoodEntries(this.repository);

  Future<List<MoodEntry>> call({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    int? offset,
  }) async {
    if (startDate != null && endDate != null) {
      return await repository.getMoodEntriesByDateRange(startDate, endDate);
    } else {
      final allEntries = await repository.getAllMoodEntries();

      // 날짜순 정렬 (최신순)
      allEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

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

/// 무드 통계 조회 UseCase
class GetMoodStatistics {
  final MoodRepository repository;

  const GetMoodStatistics(this.repository);

  Future<MoodStatistics> call({DateTime? startDate, DateTime? endDate}) async {
    return await repository.getMoodStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }
}

/// 무드 엔트리 검색 UseCase
class SearchMoodEntries {
  final MoodRepository repository;

  const SearchMoodEntries(this.repository);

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

/// 무드 엔트리 동기화 UseCase
class SyncMoodEntries {
  final MoodRepository repository;

  const SyncMoodEntries(this.repository);

  Future<void> call() async {
    await repository.syncMoodEntries();
  }
}

/// 무드 엔트리 백업 UseCase
class BackupMoodEntries {
  final MoodRepository repository;

  const BackupMoodEntries(this.repository);

  Future<void> call() async {
    await repository.backupMoodEntries();
  }
}

/// 무드 엔트리 복원 UseCase
class RestoreMoodEntries {
  final MoodRepository repository;

  const RestoreMoodEntries(this.repository);

  Future<void> call() async {
    await repository.restoreMoodEntries();
  }
}

/// 무드 엔트리 연속 기록 조회 UseCase
class GetMoodStreak {
  final MoodRepository repository;

  const GetMoodStreak(this.repository);

  Future<int> call() async {
    final statistics = await repository.getMoodStatistics();
    return statistics.currentStreak;
  }
}

/// 무드 엔트리 월별 조회 UseCase
class GetMoodEntriesByMonth {
  final MoodRepository repository;

  const GetMoodEntriesByMonth(this.repository);

  Future<List<MoodEntry>> call(int year, int month) async {
    return await repository.getMoodEntriesByMonth(year, month);
  }
}

/// 무드 엔트리 주별 조회 UseCase
class GetMoodEntriesByWeek {
  final MoodRepository repository;

  const GetMoodEntriesByWeek(this.repository);

  Future<List<MoodEntry>> call(DateTime weekStart) async {
    return await repository.getMoodEntriesByWeek(weekStart);
  }
}
