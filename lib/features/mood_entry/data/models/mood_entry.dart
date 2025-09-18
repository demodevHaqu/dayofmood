import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'mood_entry.freezed.dart';
part 'mood_entry.g.dart';

/// 무드 엔트리 데이터 모델
/// Freezed를 사용하여 불변 객체로 생성
@freezed
@HiveType(typeId: 0)
class MoodEntry with _$MoodEntry {
  const factory MoodEntry({
    @HiveField(0) required String id,
    @HiveField(1) required int moodLevel, // -2 ~ +2
    @HiveField(2) String? memo, // 한 줄 메모 (선택사항)
    @HiveField(3) @Default([]) List<String> tags, // 태그 리스트
    @HiveField(4) required DateTime createdAt,
    @HiveField(5) required DateTime updatedAt,
    @HiveField(6) @Default(false) bool isSynced, // Supabase 동기화 상태
    @HiveField(7) String? userId, // 사용자 ID (익명 ID)
  }) = _MoodEntry;

  factory MoodEntry.fromJson(Map<String, dynamic> json) =>
      _$MoodEntryFromJson(json);
}

/// 무드 엔트리 생성용 팩토리 클래스
class MoodEntryFactory {
  /// 새로운 무드 엔트리 생성
  static MoodEntry create({
    required int moodLevel,
    String? memo,
    List<String>? tags,
    String? userId,
  }) {
    final now = DateTime.now();

    return MoodEntry(
      id: _generateId(),
      moodLevel: moodLevel,
      memo: memo,
      tags: tags ?? [],
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      userId: userId,
    );
  }

  /// 기존 무드 엔트리 업데이트
  static MoodEntry update({
    required MoodEntry existing,
    int? moodLevel,
    String? memo,
    List<String>? tags,
  }) {
    return existing.copyWith(
      moodLevel: moodLevel ?? existing.moodLevel,
      memo: memo ?? existing.memo,
      tags: tags ?? existing.tags,
      updatedAt: DateTime.now(),
      isSynced: false, // 업데이트 시 동기화 상태 초기화
    );
  }

  /// 무드 엔트리 동기화 상태 업데이트
  static MoodEntry markAsSynced(MoodEntry entry) {
    return entry.copyWith(isSynced: true);
  }

  /// 고유 ID 생성 (UUID 대신 간단한 타임스탬프 기반)
  static String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}

/// 무드 엔트리 유효성 검사 클래스
class MoodEntryValidator {
  /// 무드 레벨 유효성 검사
  static bool isValidMoodLevel(int moodLevel) {
    return moodLevel >= -2 && moodLevel <= 2;
  }

  /// 메모 길이 유효성 검사
  static bool isValidMemo(String? memo) {
    if (memo == null) return true;
    return memo.length <= 200; // 최대 200자
  }

  /// 태그 유효성 검사
  static bool isValidTags(List<String> tags) {
    if (tags.length > 10) return false; // 최대 10개 태그
    return tags.every((tag) => tag.isNotEmpty && tag.length <= 20);
  }

  /// 전체 무드 엔트리 유효성 검사
  static bool isValid(MoodEntry entry) {
    return isValidMoodLevel(entry.moodLevel) &&
        isValidMemo(entry.memo) &&
        isValidTags(entry.tags);
  }

  /// 유효성 검사 에러 메시지 반환
  static List<String> getValidationErrors(MoodEntry entry) {
    final errors = <String>[];

    if (!isValidMoodLevel(entry.moodLevel)) {
      errors.add('무드 레벨은 -2부터 2까지의 값이어야 합니다.');
    }

    if (!isValidMemo(entry.memo)) {
      errors.add('메모는 200자를 초과할 수 없습니다.');
    }

    if (!isValidTags(entry.tags)) {
      errors.add('태그는 최대 10개까지, 각각 20자 이하여야 합니다.');
    }

    return errors;
  }
}

/// 무드 엔트리 확장 메서드
extension MoodEntryExtensions on MoodEntry {
  /// 무드 레벨이 유효한지 확인
  bool get isValidMoodLevel => MoodEntryValidator.isValidMoodLevel(moodLevel);

  /// 메모가 있는지 확인
  bool get hasMemo => memo != null && memo!.isNotEmpty;

  /// 태그가 있는지 확인
  bool get hasTags => tags.isNotEmpty;

  /// 오늘 생성된 엔트리인지 확인
  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  /// 어제 생성된 엔트리인지 확인
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return createdAt.year == yesterday.year &&
        createdAt.month == yesterday.month &&
        createdAt.day == yesterday.day;
  }

  /// 이번 주에 생성된 엔트리인지 확인
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return createdAt.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        createdAt.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// 이번 달에 생성된 엔트리인지 확인
  bool get isThisMonth {
    final now = DateTime.now();
    return createdAt.year == now.year && createdAt.month == now.month;
  }

  /// 엔트리가 수정되었는지 확인
  bool get isModified => createdAt != updatedAt;

  /// 엔트리가 동기화되었는지 확인
  bool get isSynced => this.isSynced;

  /// 엔트리가 동기화 대기 중인지 확인
  bool get isPendingSync => !isSynced;
}
