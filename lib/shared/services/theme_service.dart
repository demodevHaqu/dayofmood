import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/theme_utils.dart';

/// 테마 상태 관리 서비스
/// Riverpod을 사용한 상태 관리
class ThemeService extends StateNotifier<ThemeState> {
  ThemeService() : super(ThemeState());

  /// 무드 레벨 변경
  void changeMoodLevel(int moodLevel) {
    if (moodLevel < -2 || moodLevel > 2) {
      throw ArgumentError('Mood level must be between -2 and 2');
    }

    state = state.copyWith(moodLevel: moodLevel, lastUpdated: DateTime.now());
  }

  /// 다크 모드 토글
  void toggleDarkMode() {
    state = state.copyWith(isDark: !state.isDark, lastUpdated: DateTime.now());
  }

  /// 다크 모드 설정
  void setDarkMode(bool isDark) {
    state = state.copyWith(isDark: isDark, lastUpdated: DateTime.now());
  }

  /// 테마 애니메이션 설정
  void setAnimationEnabled(bool enabled) {
    state = state.copyWith(
      animationEnabled: enabled,
      lastUpdated: DateTime.now(),
    );
  }

  /// 테마 애니메이션 속도 설정
  void setAnimationSpeed(AnimationSpeed speed) {
    state = state.copyWith(animationSpeed: speed, lastUpdated: DateTime.now());
  }

  /// 테마 리셋
  void resetTheme() {
    state = ThemeState();
  }

  /// 현재 테마 데이터 가져오기
  ThemeData get currentTheme {
    return ThemeUtils.createMoodTheme(state.moodLevel, isDark: state.isDark);
  }

  /// 현재 색상 스킴 가져오기
  ColorScheme get currentColorScheme {
    return ThemeUtils.createMoodColorScheme(
      state.moodLevel,
      isDark: state.isDark,
    );
  }

  /// 현재 무드 색상 가져오기
  Color get currentMoodColor {
    return AppColors.getMoodColor(state.moodLevel);
  }

  /// 현재 무드 배경 색상 가져오기
  Color get currentMoodBackgroundColor {
    return AppColors.getMoodBackgroundColor(state.moodLevel);
  }

  /// 현재 무드 텍스트 색상 가져오기
  Color get currentMoodTextColor {
    return AppColors.getMoodTextColor(state.moodLevel);
  }

  /// 현재 무드 그라데이션 가져오기
  LinearGradient get currentMoodGradient {
    return ThemeUtils.createMoodGradient(state.moodLevel, isDark: state.isDark);
  }

  /// 현재 무드 그림자 가져오기
  List<BoxShadow> get currentMoodShadow {
    return ThemeUtils.createMoodShadow(state.moodLevel);
  }

  /// 현재 무드 테두리 반경 가져오기
  BorderRadius get currentMoodBorderRadius {
    return ThemeUtils.createMoodBorderRadius(state.moodLevel);
  }

  /// 현재 애니메이션 지속 시간 가져오기
  Duration get currentAnimationDuration {
    if (!state.animationEnabled) {
      return Duration.zero;
    }

    final baseDuration = ThemeUtils.createMoodAnimationDuration(
      state.moodLevel,
    );

    switch (state.animationSpeed) {
      case AnimationSpeed.slow:
        return Duration(
          milliseconds: (baseDuration.inMilliseconds * 1.5).round(),
        );
      case AnimationSpeed.normal:
        return baseDuration;
      case AnimationSpeed.fast:
        return Duration(
          milliseconds: (baseDuration.inMilliseconds * 0.5).round(),
        );
    }
  }

  /// 현재 애니메이션 커브 가져오기
  Curve get currentAnimationCurve {
    return ThemeUtils.createMoodCurve(state.moodLevel);
  }
}

/// 테마 상태 클래스
class ThemeState {
  final int moodLevel;
  final bool isDark;
  final bool animationEnabled;
  final AnimationSpeed animationSpeed;
  final DateTime lastUpdated;

  ThemeState({
    this.moodLevel = 0,
    this.isDark = false,
    this.animationEnabled = true,
    this.animationSpeed = AnimationSpeed.normal,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime(2024, 1, 1);

  ThemeState copyWith({
    int? moodLevel,
    bool? isDark,
    bool? animationEnabled,
    AnimationSpeed? animationSpeed,
    DateTime? lastUpdated,
  }) {
    return ThemeState(
      moodLevel: moodLevel ?? this.moodLevel,
      isDark: isDark ?? this.isDark,
      animationEnabled: animationEnabled ?? this.animationEnabled,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ThemeState &&
        other.moodLevel == moodLevel &&
        other.isDark == isDark &&
        other.animationEnabled == animationEnabled &&
        other.animationSpeed == animationSpeed &&
        other.lastUpdated == lastUpdated;
  }

  @override
  int get hashCode {
    return moodLevel.hashCode ^
        isDark.hashCode ^
        animationEnabled.hashCode ^
        animationSpeed.hashCode ^
        lastUpdated.hashCode;
  }

  @override
  String toString() {
    return 'ThemeState('
        'moodLevel: $moodLevel, '
        'isDark: $isDark, '
        'animationEnabled: $animationEnabled, '
        'animationSpeed: $animationSpeed, '
        'lastUpdated: $lastUpdated'
        ')';
  }
}

/// 애니메이션 속도 열거형
enum AnimationSpeed { slow, normal, fast }

/// 테마 서비스 Provider
final themeServiceProvider = StateNotifierProvider<ThemeService, ThemeState>((
  ref,
) {
  return ThemeService();
});

/// 현재 테마 Provider
final currentThemeProvider = Provider<ThemeData>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentTheme;
});

/// 현재 색상 스킴 Provider
final currentColorSchemeProvider = Provider<ColorScheme>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentColorScheme;
});

/// 현재 무드 색상 Provider
final currentMoodColorProvider = Provider<Color>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodColor;
});

/// 현재 무드 배경 색상 Provider
final currentMoodBackgroundColorProvider = Provider<Color>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodBackgroundColor;
});

/// 현재 무드 텍스트 색상 Provider
final currentMoodTextColorProvider = Provider<Color>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodTextColor;
});

/// 현재 무드 그라데이션 Provider
final currentMoodGradientProvider = Provider<LinearGradient>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodGradient;
});

/// 현재 무드 그림자 Provider
final currentMoodShadowProvider = Provider<List<BoxShadow>>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodShadow;
});

/// 현재 무드 테두리 반경 Provider
final currentMoodBorderRadiusProvider = Provider<BorderRadius>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentMoodBorderRadius;
});

/// 현재 애니메이션 지속 시간 Provider
final currentAnimationDurationProvider = Provider<Duration>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentAnimationDuration;
});

/// 현재 애니메이션 커브 Provider
final currentAnimationCurveProvider = Provider<Curve>((ref) {
  final themeService = ref.read(themeServiceProvider.notifier);
  return themeService.currentAnimationCurve;
});
