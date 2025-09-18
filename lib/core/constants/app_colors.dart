import 'package:flutter/material.dart';

/// 무드별 색상 상수 정의
/// 5단계 기분에 따른 색상 매핑
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  /// 무드 레벨별 색상 매핑
  /// -2: 아주 나쁨, -1: 나쁨, 0: 보통, +1: 좋음, +2: 아주 좋음
  static const Map<int, Color> moodColors = {
    -2: Color(0xFF0D1B2A), // Midnight - 아주 나쁨
    -1: Color(0xFFB9A4FF), // Lavender Haze - 나쁨
    0: Color(0xFF9EC5FE), // Cloud - 보통
    1: Color(0xFF7AD9C0), // Mint Breeze - 좋음
    2: Color(0xFFFFD166), // Sunshine - 아주 좋음
  };

  /// 무드별 배경 색상 (라이트 모드)
  static const Map<int, Color> moodBackgroundColors = {
    -2: Color(0xFF0D1B2A), // Midnight
    -1: Color(0xFFF0EBFF), // Light Lavender
    0: Color(0xFFF0F7FF), // Light Blue
    1: Color(0xFFE8F8F5), // Light Mint
    2: Color(0xFFFFF8E1), // Light Yellow
  };

  /// 무드별 텍스트 색상
  static const Map<int, Color> moodTextColors = {
    -2: Color(0xFFFFFFFF), // White on dark
    -1: Color(0xFF4A3C6B), // Dark purple
    0: Color(0xFF1E3A8A), // Dark blue
    1: Color(0xFF065F46), // Dark green
    2: Color(0xFF92400E), // Dark orange
  };

  /// 기본 색상 팔레트
  static const Color primary = Color(0xFF7AD9C0); // Mint Breeze
  static const Color secondary = Color(0xFF9EC5FE); // Cloud
  static const Color accent = Color(0xFFFFD166); // Sunshine

  /// 중성 색상
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);

  /// 상태 색상
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  /// 현재 무드에 따른 색상 가져오기
  static Color getMoodColor(int moodLevel) {
    return moodColors[moodLevel] ?? moodColors[0]!;
  }

  /// 현재 무드에 따른 배경 색상 가져오기
  static Color getMoodBackgroundColor(int moodLevel) {
    return moodBackgroundColors[moodLevel] ?? moodBackgroundColors[0]!;
  }

  /// 현재 무드에 따른 텍스트 색상 가져오기
  static Color getMoodTextColor(int moodLevel) {
    return moodTextColors[moodLevel] ?? moodTextColors[0]!;
  }
}
