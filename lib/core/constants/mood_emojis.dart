/// 무드별 이모지 상수 정의
/// 5단계 기분에 따른 이모지 매핑
class MoodEmojis {
  // Private constructor to prevent instantiation
  MoodEmojis._();

  /// 무드 레벨별 이모지 매핑
  /// -2: 아주 나쁨, -1: 나쁨, 0: 보통, +1: 좋음, +2: 아주 좋음
  static const Map<int, String> moodEmojis = {
    -2: '😣', // 아주 나쁨
    -1: '🙁', // 나쁨
    0: '😐', // 보통
    1: '🙂', // 좋음
    2: '😀', // 아주 좋음
  };

  /// 무드 레벨별 라벨
  static const Map<int, String> moodLabels = {
    -2: '아주 나쁨',
    -1: '나쁨',
    0: '보통',
    1: '좋음',
    2: '아주 좋음',
  };

  /// 무드 레벨별 영어 라벨
  static const Map<int, String> moodLabelsEn = {
    -2: 'Very Bad',
    -1: 'Bad',
    0: 'Neutral',
    1: 'Good',
    2: 'Very Good',
  };

  /// 무드 레벨별 설명
  static const Map<int, String> moodDescriptions = {
    -2: '정말 힘든 하루였어요',
    -1: '좀 힘든 하루였어요',
    0: '평범한 하루였어요',
    1: '좋은 하루였어요',
    2: '정말 좋은 하루였어요',
  };

  /// 모든 무드 레벨 리스트
  static const List<int> allMoodLevels = [-2, -1, 0, 1, 2];

  /// 현재 무드에 따른 이모지 가져오기
  static String getMoodEmoji(int moodLevel) {
    return moodEmojis[moodLevel] ?? moodEmojis[0]!;
  }

  /// 현재 무드에 따른 라벨 가져오기
  static String getMoodLabel(int moodLevel) {
    return moodLabels[moodLevel] ?? moodLabels[0]!;
  }

  /// 현재 무드에 따른 영어 라벨 가져오기
  static String getMoodLabelEn(int moodLevel) {
    return moodLabelsEn[moodLevel] ?? moodLabelsEn[0]!;
  }

  /// 현재 무드에 따른 설명 가져오기
  static String getMoodDescription(int moodLevel) {
    return moodDescriptions[moodLevel] ?? moodDescriptions[0]!;
  }

  /// 무드 레벨이 유효한지 확인
  static bool isValidMoodLevel(int moodLevel) {
    return moodEmojis.containsKey(moodLevel);
  }

  /// 무드 레벨을 0-100 스케일로 변환 (차트용)
  static double moodLevelToPercentage(int moodLevel) {
    // -2 ~ +2를 0 ~ 100으로 변환
    return ((moodLevel + 2) / 4) * 100;
  }

  /// 0-100 스케일을 무드 레벨로 변환
  static int percentageToMoodLevel(double percentage) {
    // 0 ~ 100을 -2 ~ +2로 변환
    return ((percentage / 100) * 4 - 2).round().clamp(-2, 2);
  }
}
