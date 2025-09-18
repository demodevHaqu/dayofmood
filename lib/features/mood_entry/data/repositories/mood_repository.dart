import '../models/mood_entry.dart';

/// 무드 엔트리 Repository 인터페이스
/// 데이터 저장소 추상화를 위한 계약 정의
abstract class MoodRepository {
  /// ID로 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryById(String id);

  /// 날짜로 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryByDate(DateTime date);

  /// 모든 무드 엔트리 조회 (최신순 정렬)
  Future<List<MoodEntry>> getAllMoodEntries();

  /// 무드 엔트리 저장
  Future<MoodEntry> saveMoodEntry(MoodEntry entry);

  /// 무드 엔트리 업데이트
  Future<MoodEntry> updateMoodEntry(MoodEntry entry);

  /// 무드 엔트리 삭제
  Future<void> deleteMoodEntry(String id);

  /// 날짜로 무드 엔트리 삭제
  Future<void> deleteMoodEntryByDate(DateTime date);

  /// 무드 통계 조회
  Future<Map<String, dynamic>> getMoodStatistics();

  /// 동기화 대기 중인 엔트리 조회
  Future<List<MoodEntry>> getPendingSyncEntries();

  /// 엔트리 동기화 상태 업데이트
  Future<void> markAsSynced(String id);

  /// 모든 데이터 삭제 (개발/테스트용)
  Future<void> clearAllData();

  /// 데이터베이스 크기 조회
  int get dataCount;
}
