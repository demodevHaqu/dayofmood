import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/mood_entry.dart';
import '../../data/repositories/simple_mood_repository.dart';

/// 간단한 Repository Provider
final simpleMoodRepositoryProvider = Provider<SimpleMoodRepository>((ref) {
  return SimpleMoodRepository();
});

/// 무드 엔트리 저장 상태 관리
class SimpleMoodEntryNotifier extends StateNotifier<AsyncValue<MoodEntry?>> {
  final SimpleMoodRepository _repository;

  SimpleMoodEntryNotifier(this._repository)
    : super(const AsyncValue.loading()) {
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
        final newEntry = MoodEntry(
          id: '',
          moodLevel: moodLevel,
          memo: memo,
          tags: tags ?? [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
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
}

final simpleMoodEntryNotifierProvider =
    StateNotifierProvider<SimpleMoodEntryNotifier, AsyncValue<MoodEntry?>>((
      ref,
    ) {
      final repository = ref.watch(simpleMoodRepositoryProvider);
      return SimpleMoodEntryNotifier(repository);
    });

/// 무드 엔트리 리스트 상태 관리
class SimpleMoodEntriesNotifier
    extends StateNotifier<AsyncValue<List<MoodEntry>>> {
  final SimpleMoodRepository _repository;

  SimpleMoodEntriesNotifier(this._repository)
    : super(const AsyncValue.loading()) {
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
}

final simpleMoodEntriesNotifierProvider =
    StateNotifierProvider<
      SimpleMoodEntriesNotifier,
      AsyncValue<List<MoodEntry>>
    >((ref) {
      final repository = ref.watch(simpleMoodRepositoryProvider);
      return SimpleMoodEntriesNotifier(repository);
    });
