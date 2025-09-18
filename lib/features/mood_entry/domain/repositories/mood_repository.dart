import '../../data/models/mood_entry.dart';

/// 무드 엔트리 Repository 인터페이스
/// Clean Architecture의 Domain Layer에 위치
abstract class MoodRepository {
  /// 모든 무드 엔트리 조회
  Future<List<MoodEntry>> getAllMoodEntries();

  /// 특정 ID의 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryById(String id);

  /// 특정 날짜의 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryByDate(DateTime date);

  /// 날짜 범위의 무드 엔트리들 조회
  Future<List<MoodEntry>> getMoodEntriesByDateRange(
    DateTime startDate,
    DateTime endDate,
  );

  /// 특정 월의 무드 엔트리들 조회
  Future<List<MoodEntry>> getMoodEntriesByMonth(int year, int month);

  /// 특정 주의 무드 엔트리들 조회
  Future<List<MoodEntry>> getMoodEntriesByWeek(DateTime weekStart);

  /// 무드 엔트리 저장
  Future<MoodEntry> saveMoodEntry(MoodEntry entry);

  /// 무드 엔트리 업데이트
  Future<MoodEntry> updateMoodEntry(MoodEntry entry);

  /// 무드 엔트리 삭제
  Future<void> deleteMoodEntry(String id);

  /// 특정 날짜의 무드 엔트리 삭제
  Future<void> deleteMoodEntryByDate(DateTime date);

  /// 모든 무드 엔트리 삭제
  Future<void> deleteAllMoodEntries();

  /// 동기화되지 않은 무드 엔트리들 조회
  Future<List<MoodEntry>> getUnsyncedMoodEntries();

  /// 무드 엔트리 동기화 상태 업데이트
  Future<void> markAsSynced(String id);

  /// 무드 엔트리 개수 조회
  Future<int> getMoodEntryCount();

  /// 특정 날짜 범위의 무드 엔트리 개수 조회
  Future<int> getMoodEntryCountByDateRange(
    DateTime startDate,
    DateTime endDate,
  );

  /// 무드 엔트리 통계 조회
  Future<MoodStatistics> getMoodStatistics({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// 무드 엔트리 검색
  Future<List<MoodEntry>> searchMoodEntries({
    String? query,
    List<String>? tags,
    int? moodLevel,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// 무드 엔트리 백업 (로컬 → 클라우드)
  Future<void> backupMoodEntries();

  /// 무드 엔트리 복원 (클라우드 → 로컬)
  Future<void> restoreMoodEntries();

  /// 무드 엔트리 동기화
  Future<void> syncMoodEntries();
}

/// 무드 통계 데이터 클래스
class MoodStatistics {
  final int totalEntries;
  final double averageMood;
  final Map<int, int> moodDistribution;
  final List<String> topTags;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastEntryDate;
  final DateTime? firstEntryDate;

  const MoodStatistics({
    required this.totalEntries,
    required this.averageMood,
    required this.moodDistribution,
    required this.topTags,
    required this.currentStreak,
    required this.longestStreak,
    this.lastEntryDate,
    this.firstEntryDate,
  });

  /// 통계가 비어있는지 확인
  bool get isEmpty => totalEntries == 0;

  /// 통계가 있는지 확인
  bool get isNotEmpty => totalEntries > 0;

  /// 가장 많이 기록된 무드 레벨
  int get mostCommonMood {
    if (moodDistribution.isEmpty) return 0;
    return moodDistribution.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// 가장 적게 기록된 무드 레벨
  int get leastCommonMood {
    if (moodDistribution.isEmpty) return 0;
    return moodDistribution.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
  }

  /// 무드 분포 비율 계산
  Map<int, double> get moodDistributionPercentage {
    if (totalEntries == 0) return {};

    return moodDistribution.map(
      (key, value) => MapEntry(key, (value / totalEntries) * 100),
    );
  }

  /// 평균 무드 레벨을 이모지로 변환
  String get averageMoodEmoji {
    if (averageMood < -1.5) return '😣';
    if (averageMood < -0.5) return '🙁';
    if (averageMood < 0.5) return '😐';
    if (averageMood < 1.5) return '🙂';
    return '😀';
  }

  /// 평균 무드 레벨을 라벨로 변환
  String get averageMoodLabel {
    if (averageMood < -1.5) return '아주 나쁨';
    if (averageMood < -0.5) return '나쁨';
    if (averageMood < 0.5) return '보통';
    if (averageMood < 1.5) return '좋음';
    return '아주 좋음';
  }

  @override
  String toString() {
    return 'MoodStatistics('
        'totalEntries: $totalEntries, '
        'averageMood: $averageMood, '
        'currentStreak: $currentStreak, '
        'longestStreak: $longestStreak'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MoodStatistics &&
        other.totalEntries == totalEntries &&
        other.averageMood == averageMood &&
        other.moodDistribution == moodDistribution &&
        other.topTags == topTags &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.lastEntryDate == lastEntryDate &&
        other.firstEntryDate == firstEntryDate;
  }

  @override
  int get hashCode {
    return totalEntries.hashCode ^
        averageMood.hashCode ^
        moodDistribution.hashCode ^
        topTags.hashCode ^
        currentStreak.hashCode ^
        longestStreak.hashCode ^
        lastEntryDate.hashCode ^
        firstEntryDate.hashCode;
  }
}
