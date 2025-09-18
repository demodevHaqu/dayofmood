import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// 테마 관련 유틸리티 함수들
class ThemeUtils {
  // Private constructor to prevent instantiation
  ThemeUtils._();

  /// 무드 레벨에 따른 ColorScheme 생성
  static ColorScheme createMoodColorScheme(
    int moodLevel, {
    bool isDark = false,
  }) {
    final moodColor = AppColors.getMoodColor(moodLevel);
    final moodBackgroundColor = AppColors.getMoodBackgroundColor(moodLevel);
    final moodTextColor = AppColors.getMoodTextColor(moodLevel);

    if (isDark) {
      return ColorScheme.dark(
        primary: moodColor,
        secondary: moodColor.withValues(alpha: 0.7),
        surface: moodBackgroundColor.withValues(alpha: 0.1),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: moodTextColor,
        error: AppColors.error,
        onError: Colors.white,
      );
    } else {
      return ColorScheme.light(
        primary: moodColor,
        secondary: moodColor.withValues(alpha: 0.7),
        surface: moodBackgroundColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: moodTextColor,
        error: AppColors.error,
        onError: Colors.white,
      );
    }
  }

  /// 무드 레벨에 따른 ThemeData 생성
  static ThemeData createMoodTheme(int moodLevel, {bool isDark = false}) {
    final colorScheme = createMoodColorScheme(moodLevel, isDark: isDark);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: isDark ? Brightness.dark : Brightness.light,

      // AppBar 테마
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),

      // Card 테마
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // ElevatedButton 테마
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // TextButton 테마
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),

      // InputDecoration 테마
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),

      // BottomNavigationBar 테마
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // FloatingActionButton 테마
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 4,
      ),

      // Divider 테마
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withValues(alpha: 0.3),
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// 무드 레벨에 따른 그라데이션 생성
  static LinearGradient createMoodGradient(
    int moodLevel, {
    bool isDark = false,
  }) {
    final moodColor = AppColors.getMoodColor(moodLevel);
    final backgroundColor = AppColors.getMoodBackgroundColor(moodLevel);

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        moodColor.withValues(alpha: 0.1),
        backgroundColor.withValues(alpha: 0.3),
        moodColor.withValues(alpha: 0.05),
      ],
    );
  }

  /// 무드 레벨에 따른 BoxShadow 생성
  static List<BoxShadow> createMoodShadow(int moodLevel) {
    final moodColor = AppColors.getMoodColor(moodLevel);

    return [
      BoxShadow(
        color: moodColor.withValues(alpha: 0.2),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: moodColor.withValues(alpha: 0.1),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// 무드 레벨에 따른 BorderRadius 생성
  static BorderRadius createMoodBorderRadius(int moodLevel) {
    // 무드 레벨에 따라 다른 둥근 정도 적용
    const baseRadius = 16.0;
    final multiplier = (moodLevel + 2) / 4; // -2~2를 0~1로 변환
    final radius = baseRadius + (multiplier * 8); // 16~24 범위

    return BorderRadius.circular(radius);
  }

  /// 무드 레벨에 따른 애니메이션 Duration 생성
  static Duration createMoodAnimationDuration(int moodLevel) {
    // 무드 레벨에 따라 다른 애니메이션 속도 적용
    const baseDuration = 300; // 기본 300ms
    final multiplier = (moodLevel + 2) / 4; // -2~2를 0~1로 변환
    final duration = baseDuration + (multiplier * 200); // 300~500ms 범위

    return Duration(milliseconds: duration.round());
  }

  /// 무드 레벨에 따른 Curve 생성
  static Curve createMoodCurve(int moodLevel) {
    // 무드 레벨에 따라 다른 애니메이션 커브 적용
    switch (moodLevel) {
      case -2:
        return Curves.easeInOut; // 부드러운 전환
      case -1:
        return Curves.easeOut;
      case 0:
        return Curves.linear;
      case 1:
        return Curves.easeIn;
      case 2:
        return Curves.elasticOut; // 탄성 있는 전환
      default:
        return Curves.easeInOut;
    }
  }

  /// 무드 레벨에 따른 전체 애니메이션 설정 생성
  static Map<String, dynamic> createMoodAnimationConfig(int moodLevel) {
    return {
      'duration': createMoodAnimationDuration(moodLevel),
      'curve': createMoodCurve(moodLevel),
      'borderRadius': createMoodBorderRadius(moodLevel),
      'shadow': createMoodShadow(moodLevel),
      'gradient': createMoodGradient(moodLevel),
    };
  }
}
