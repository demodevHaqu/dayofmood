import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/mood_entry.dart';
import '../../data/repositories/hive_mood_repository.dart';
import '../../data/repositories/mood_repository.dart';

/// Hive Repository Provider
final moodRepositoryProvider = Provider<MoodRepository>((ref) {
  return ref.watch(hiveMoodRepositoryProvider);
});

/// 무드 엔트리 저장 상태 관리
class MoodEntryNotifier extends StateNotifier<AsyncValue<MoodEntry?>> {
  final MoodRepository _repository;

  MoodEntryNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadTodayMoodEntry();
  }

  Future<void> _loadTodayMoodEntry() async {
    try {
      final entry = await _repository.getMoodEntryByDate(DateTime.now());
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
      // 오늘 이미 기록이 있는지 확인
      final today = DateTime.now();
      final existingEntry = await _repository.getMoodEntryByDate(today);

      if (existingEntry != null) {
        // 기존 엔트리 업데이트
        final updatedEntry = existingEntry.copyWith(
          moodLevel: moodLevel,
          memo: memo,
          tags: tags ?? existingEntry.tags,
          updatedAt: DateTime.now(),
        );
        await _repository.updateMoodEntry(updatedEntry);
        state = AsyncValue.data(updatedEntry);
      } else {
        // 새로운 엔트리 생성
        final newEntry = MoodEntryFactory.create(
          moodLevel: moodLevel,
          memo: memo,
          tags: tags,
        );
        final savedEntry = await _repository.saveMoodEntry(newEntry);
        state = AsyncValue.data(savedEntry);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadTodayMoodEntry();
  }

  Future<void> deleteTodayEntry() async {
    try {
      await _repository.deleteMoodEntryByDate(DateTime.now());
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final moodEntryNotifierProvider =
    StateNotifierProvider<MoodEntryNotifier, AsyncValue<MoodEntry?>>((ref) {
      final repository = ref.watch(moodRepositoryProvider);
      return MoodEntryNotifier(repository);
    });

/// 무드 엔트리 리스트 상태 관리
class MoodEntriesNotifier extends StateNotifier<AsyncValue<List<MoodEntry>>> {
  final MoodRepository _repository;

  MoodEntriesNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadMoodEntries();
  }

  Future<void> _loadMoodEntries() async {
    try {
      final entries = await _repository.getAllMoodEntries();
      state = AsyncValue.data(entries);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadMoodEntries();
  }

  Future<void> deleteEntry(String id) async {
    try {
      await _repository.deleteMoodEntry(id);
      // 현재 상태에서 삭제된 엔트리 제거
      state.whenData((entries) {
        final updatedEntries = entries
            .where((entry) => entry.id != id)
            .toList();
        state = AsyncValue.data(updatedEntries);
      });
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateEntry(MoodEntry entry) async {
    try {
      final updatedEntry = await _repository.updateMoodEntry(entry);
      // 현재 상태에서 업데이트된 엔트리 교체
      state.whenData((entries) {
        final updatedEntries = entries
            .map((e) => e.id == entry.id ? updatedEntry : e)
            .toList();
        state = AsyncValue.data(updatedEntries);
      });
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final moodEntriesNotifierProvider =
    StateNotifierProvider<MoodEntriesNotifier, AsyncValue<List<MoodEntry>>>((
      ref,
    ) {
      final repository = ref.watch(moodRepositoryProvider);
      return MoodEntriesNotifier(repository);
    });

/// 무드 통계 상태 관리
class MoodStatisticsNotifier
    extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final MoodRepository _repository;

  MoodStatisticsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final statistics = await _repository.getMoodStatistics();
      state = AsyncValue.data(statistics);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadStatistics();
  }
}

final moodStatisticsNotifierProvider =
    StateNotifierProvider<
      MoodStatisticsNotifier,
      AsyncValue<Map<String, dynamic>>
    >((ref) {
      final repository = ref.watch(moodRepositoryProvider);
      return MoodStatisticsNotifier(repository);
    });

/// 동기화 대기 중인 엔트리 상태 관리
class PendingSyncNotifier extends StateNotifier<AsyncValue<List<MoodEntry>>> {
  final MoodRepository _repository;

  PendingSyncNotifier(this._repository) : super(const AsyncValue.loading()) {
    _loadPendingSyncEntries();
  }

  Future<void> _loadPendingSyncEntries() async {
    try {
      final entries = await _repository.getPendingSyncEntries();
      state = AsyncValue.data(entries);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await _loadPendingSyncEntries();
  }

  Future<void> markAsSynced(String id) async {
    try {
      await _repository.markAsSynced(id);
      // 현재 상태에서 동기화된 엔트리 제거
      state.whenData((entries) {
        final updatedEntries = entries
            .where((entry) => entry.id != id)
            .toList();
        state = AsyncValue.data(updatedEntries);
      });
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final pendingSyncNotifierProvider =
    StateNotifierProvider<PendingSyncNotifier, AsyncValue<List<MoodEntry>>>((
      ref,
    ) {
      final repository = ref.watch(moodRepositoryProvider);
      return PendingSyncNotifier(repository);
    });
