import 'package:intl/intl.dart';

/// 날짜 관련 유틸리티 함수들
class DateUtils {
  // Private constructor to prevent instantiation
  DateUtils._();

  /// 오늘 날짜를 YYYY-MM-DD 형식으로 반환
  static String getTodayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// DateTime을 YYYY-MM-DD 형식으로 변환
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// DateTime을 MM월 DD일 형식으로 변환
  static String formatDateKorean(DateTime date) {
    return DateFormat('MM월 dd일').format(date);
  }

  /// DateTime을 YYYY년 MM월 DD일 형식으로 변환
  static String formatDateKoreanFull(DateTime date) {
    return DateFormat('yyyy년 MM월 dd일').format(date);
  }

  /// DateTime을 요일 포함 형식으로 변환 (예: 1월 15일 (월))
  static String formatDateWithWeekday(DateTime date) {
    final weekday = _getWeekdayKorean(date.weekday);
    return '${DateFormat('MM월 dd일').format(date)} ($weekday)';
  }

  /// DateTime을 시간 형식으로 변환 (예: 오후 2:30)
  static String formatTime(DateTime date) {
    return DateFormat('a h:mm', 'ko').format(date);
  }

  /// DateTime을 상대적 시간으로 변환 (예: 2시간 전, 3일 전)
  static String formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}일 전';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}시간 전';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}분 전';
    } else {
      return '방금 전';
    }
  }

  /// 두 날짜가 같은 날인지 확인
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// 오늘인지 확인
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// 어제인지 확인
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  /// 이번 주인지 확인
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// 이번 달인지 확인
  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// 특정 날짜의 시작 시간 (00:00:00)
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// 특정 날짜의 끝 시간 (23:59:59)
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  /// 주의 시작일 (월요일) 반환
  static DateTime startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  /// 주의 마지막일 (일요일) 반환
  static DateTime endOfWeek(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  /// 달의 시작일 반환
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// 달의 마지막일 반환
  static DateTime endOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  /// 요일 번호를 한국어로 변환
  static String _getWeekdayKorean(int weekday) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return weekdays[weekday - 1];
  }

  /// 요일 번호를 한국어로 변환 (전체)
  static String getWeekdayKorean(int weekday) {
    const weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
    return weekdays[weekday - 1];
  }

  /// 날짜 문자열을 DateTime으로 파싱
  static DateTime? parseDate(String dateString) {
    try {
      return DateFormat('yyyy-MM-dd').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// 현재 시간을 ISO 8601 형식으로 반환
  static String getCurrentISOString() {
    return DateTime.now().toIso8601String();
  }

  /// ISO 8601 문자열을 DateTime으로 파싱
  static DateTime? parseISOString(String isoString) {
    try {
      return DateTime.parse(isoString);
    } catch (e) {
      return null;
    }
  }
}
