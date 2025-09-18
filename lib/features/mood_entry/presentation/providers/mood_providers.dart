import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/mood_entry.dart';
import '../../data/repositories/mood_repository_impl.dart';
import '../../domain/repositories/mood_repository.dart';
import '../../domain/usecases/mood_usecases_impl.dart';

/// Repository Provider
final moodRepositoryProvider = Provider<MoodRepositoryImpl>((ref) {
  return MoodRepositoryImpl();
});

/// UseCase Providers
final getTodayMoodEntryProvider = Provider<GetTodayMoodEntryImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetTodayMoodEntryImpl(repository);
});

final saveMoodEntryProvider = Provider<SaveMoodEntryImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return SaveMoodEntryImpl(repository);
});

final updateMoodEntryProvider = Provider<UpdateMoodEntryImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return UpdateMoodEntryImpl(repository);
});

final deleteMoodEntryProvider = Provider<DeleteMoodEntryImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return DeleteMoodEntryImpl(repository);
});

final deleteMoodEntryByDateProvider = Provider<DeleteMoodEntryByDateImpl>((
  ref,
) {
  final repository = ref.watch(moodRepositoryProvider);
  return DeleteMoodEntryByDateImpl(repository);
});

final getMoodEntriesProvider = Provider<GetMoodEntriesImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetMoodEntriesImpl(repository);
});

final getMoodStatisticsProvider = Provider<GetMoodStatisticsImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetMoodStatisticsImpl(repository);
});

final searchMoodEntriesProvider = Provider<SearchMoodEntriesImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return SearchMoodEntriesImpl(repository);
});

final getMoodStreakProvider = Provider<GetMoodStreakImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetMoodStreakImpl(repository);
});

final getMoodEntriesByMonthProvider = Provider<GetMoodEntriesByMonthImpl>((
  ref,
) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetMoodEntriesByMonthImpl(repository);
});

final getMoodEntriesByWeekProvider = Provider<GetMoodEntriesByWeekImpl>((ref) {
  final repository = ref.watch(moodRepositoryProvider);
  return GetMoodEntriesByWeekImpl(repository);
});

/// State Providers
final todayMoodEntryProvider = FutureProvider<MoodEntry?>((ref) async {
  final useCase = ref.watch(getTodayMoodEntryProvider);
  return await useCase.call();
});

final allMoodEntriesProvider = FutureProvider<List<MoodEntry>>((ref) async {
  final useCase = ref.watch(getMoodEntriesProvider);
  return await useCase.call();
});

final moodStatisticsProvider = FutureProvider<MoodStatistics>((ref) async {
  final useCase = ref.watch(getMoodStatisticsProvider);
  return await useCase.call();
});

final moodStreakProvider = FutureProvider<int>((ref) async {
  final useCase = ref.watch(getMoodStreakProvider);
  return await useCase.call();
});

/// 무드 엔트리 저장 상태 관리
class MoodEntryNotifier extends StateNotifier<AsyncValue<MoodEntry?>> {
  final SaveMoodEntryImpl _saveMoodEntry;
  final GetTodayMoodEntryImpl _getTodayMoodEntry;
  final Ref _ref;

  MoodEntryNotifier(this._saveMoodEntry, this._getTodayMoodEntry, this._ref)
    : super(const AsyncValue.loading()) {
    _loadTodayMoodEntry();
  }

  Future<void> _loadTodayMoodEntry() async {
    try {
      final entry = await _getTodayMoodEntry.call();
      state = AsyncValue.data(entry);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> saveMoodEntry({
    required int moodLevel,
    String? memo,
    List<String>? tags,
  }) async {
    state = const AsyncValue.loading();

    try {
      final entry = await _saveMoodEntry.call(
        moodLevel: moodLevel,
        memo: memo,
        tags: tags,
      );
      state = AsyncValue.data(entry);

      // 저장 후 오늘의 엔트리 다시 로드
      await _loadTodayMoodEntry();

      // 리스트도 새로고침
      _ref.read(moodEntriesNotifierProvider.notifier).refresh();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadTodayMoodEntry();
  }
}

final moodEntryNotifierProvider =
    StateNotifierProvider<MoodEntryNotifier, AsyncValue<MoodEntry?>>((ref) {
      final saveUseCase = ref.watch(saveMoodEntryProvider);
      final getUseCase = ref.watch(getTodayMoodEntryProvider);
      return MoodEntryNotifier(saveUseCase, getUseCase, ref);
    });

/// 무드 엔트리 리스트 상태 관리
class MoodEntriesNotifier extends StateNotifier<AsyncValue<List<MoodEntry>>> {
  final GetMoodEntriesImpl _getMoodEntries;

  MoodEntriesNotifier(this._getMoodEntries)
    : super(const AsyncValue.loading()) {
    _loadMoodEntries();
  }

  Future<void> _loadMoodEntries({
    DateTime? startDate,
    DateTime? endDate,
    int? offset,
    int? limit,
  }) async {
    try {
      final entries = await _getMoodEntries.call(
        startDate: startDate,
        endDate: endDate,
        offset: offset,
        limit: limit,
      );
      state = AsyncValue.data(entries);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadMoodEntries();
  }

  Future<void> loadByDateRange(DateTime startDate, DateTime endDate) async {
    await _loadMoodEntries(startDate: startDate, endDate: endDate);
  }

  Future<void> loadByMonth(int year, int month) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1);
    await _loadMoodEntries(startDate: startDate, endDate: endDate);
  }
}

final moodEntriesNotifierProvider =
    StateNotifierProvider<MoodEntriesNotifier, AsyncValue<List<MoodEntry>>>((
      ref,
    ) {
      final useCase = ref.watch(getMoodEntriesProvider);
      return MoodEntriesNotifier(useCase);
    });

/// 무드 통계 상태 관리
class MoodStatisticsNotifier extends StateNotifier<AsyncValue<MoodStatistics>> {
  final GetMoodStatisticsImpl _getMoodStatistics;

  MoodStatisticsNotifier(this._getMoodStatistics)
    : super(const AsyncValue.loading()) {
    _loadStatistics();
  }

  Future<void> _loadStatistics({DateTime? startDate, DateTime? endDate}) async {
    try {
      final statistics = await _getMoodStatistics.call(
        startDate: startDate,
        endDate: endDate,
      );
      state = AsyncValue.data(statistics);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadStatistics();
  }

  Future<void> loadByDateRange(DateTime startDate, DateTime endDate) async {
    await _loadStatistics(startDate: startDate, endDate: endDate);
  }
}

final moodStatisticsNotifierProvider =
    StateNotifierProvider<MoodStatisticsNotifier, AsyncValue<MoodStatistics>>((
      ref,
    ) {
      final useCase = ref.watch(getMoodStatisticsProvider);
      return MoodStatisticsNotifier(useCase);
    });
