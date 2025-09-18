import 'package:equatable/equatable.dart';

/// 앱 전체에서 사용하는 에러 클래스들
/// Equatable을 상속받아 값 비교가 가능하도록 함

/// 기본 실패 클래스
abstract class Failure extends Equatable {
  const Failure([this.message, this.code]);

  final String? message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// 서버 관련 실패
class ServerFailure extends Failure {
  const ServerFailure([super.message, super.code]);
}

/// 네트워크 관련 실패
class NetworkFailure extends Failure {
  const NetworkFailure([super.message, super.code]);
}

/// 로컬 저장소 관련 실패
class LocalStorageFailure extends Failure {
  const LocalStorageFailure([super.message, super.code]);
}

/// 인증 관련 실패
class AuthFailure extends Failure {
  const AuthFailure([super.message, super.code]);
}

/// 데이터 파싱 관련 실패
class ParsingFailure extends Failure {
  const ParsingFailure([super.message, super.code]);
}

/// 유효성 검사 관련 실패
class ValidationFailure extends Failure {
  const ValidationFailure([super.message, super.code]);
}

/// 권한 관련 실패
class PermissionFailure extends Failure {
  const PermissionFailure([super.message, super.code]);
}

/// 알림 관련 실패
class NotificationFailure extends Failure {
  const NotificationFailure([super.message, super.code]);
}

/// 기타 예상치 못한 실패
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message, super.code]);
}

/// 무드 엔트리 관련 실패
class MoodEntryFailure extends Failure {
  const MoodEntryFailure([super.message, super.code]);
}

/// 캘린더 관련 실패
class CalendarFailure extends Failure {
  const CalendarFailure([super.message, super.code]);
}

/// 테마 관련 실패
class ThemeFailure extends Failure {
  const ThemeFailure([super.message, super.code]);
}

/// 에러 메시지 헬퍼 클래스
class ErrorMessages {
  // Private constructor to prevent instantiation
  ErrorMessages._();

  // 서버 에러 메시지
  static const String serverError = '서버에 문제가 발생했습니다. 잠시 후 다시 시도해주세요.';
  static const String serverTimeout = '서버 응답이 지연되고 있습니다. 네트워크를 확인해주세요.';
  static const String serverNotFound = '요청한 데이터를 찾을 수 없습니다.';
  static const String serverUnauthorized = '인증이 필요합니다. 다시 로그인해주세요.';
  static const String serverForbidden = '접근 권한이 없습니다.';
  static const String serverInternalError = '서버 내부 오류가 발생했습니다.';

  // 네트워크 에러 메시지
  static const String networkError = '네트워크 연결을 확인해주세요.';
  static const String networkTimeout = '네트워크 연결이 시간 초과되었습니다.';
  static const String networkUnavailable = '네트워크에 연결할 수 없습니다.';

  // 로컬 저장소 에러 메시지
  static const String localStorageError = '로컬 저장소에 문제가 발생했습니다.';
  static const String localStorageFull = '저장 공간이 부족합니다.';
  static const String localStorageCorrupted = '저장된 데이터가 손상되었습니다.';

  // 인증 에러 메시지
  static const String authError = '인증에 실패했습니다.';
  static const String authExpired = '인증이 만료되었습니다.';
  static const String authInvalid = '유효하지 않은 인증 정보입니다.';

  // 데이터 파싱 에러 메시지
  static const String parsingError = '데이터를 처리하는 중 오류가 발생했습니다.';
  static const String parsingInvalidFormat = '잘못된 데이터 형식입니다.';

  // 유효성 검사 에러 메시지
  static const String validationError = '입력한 정보를 확인해주세요.';
  static const String validationRequired = '필수 입력 항목입니다.';
  static const String validationInvalid = '올바르지 않은 형식입니다.';

  // 권한 에러 메시지
  static const String permissionError = '권한이 필요합니다.';
  static const String permissionDenied = '권한이 거부되었습니다.';
  static const String permissionPermanentlyDenied = '권한이 영구적으로 거부되었습니다.';

  // 알림 에러 메시지
  static const String notificationError = '알림 설정에 문제가 발생했습니다.';
  static const String notificationPermissionDenied = '알림 권한이 필요합니다.';

  // 무드 엔트리 에러 메시지
  static const String moodEntryError = '기분 기록에 문제가 발생했습니다.';
  static const String moodEntryNotFound = '기분 기록을 찾을 수 없습니다.';
  static const String moodEntrySaveError = '기분 기록 저장에 실패했습니다.';
  static const String moodEntryLoadError = '기분 기록 불러오기에 실패했습니다.';

  // 캘린더 에러 메시지
  static const String calendarError = '캘린더 데이터에 문제가 발생했습니다.';
  static const String calendarLoadError = '캘린더 데이터를 불러올 수 없습니다.';

  // 테마 에러 메시지
  static const String themeError = '테마 설정에 문제가 발생했습니다.';
  static const String themeLoadError = '테마를 불러올 수 없습니다.';

  // 기타 에러 메시지
  static const String unexpectedError = '예상치 못한 오류가 발생했습니다.';
  static const String unknownError = '알 수 없는 오류가 발생했습니다.';

  /// 실패 타입에 따른 기본 메시지 반환
  static String getDefaultMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return serverError;
      case NetworkFailure:
        return networkError;
      case LocalStorageFailure:
        return localStorageError;
      case AuthFailure:
        return authError;
      case ParsingFailure:
        return parsingError;
      case ValidationFailure:
        return validationError;
      case PermissionFailure:
        return permissionError;
      case NotificationFailure:
        return notificationError;
      case MoodEntryFailure:
        return moodEntryError;
      case CalendarFailure:
        return calendarError;
      case ThemeFailure:
        return themeError;
      case UnexpectedFailure:
        return unexpectedError;
      default:
        return unknownError;
    }
  }

  /// 실패 객체에서 사용자 친화적인 메시지 반환
  static String getUserFriendlyMessage(Failure failure) {
    if (failure.message != null && failure.message!.isNotEmpty) {
      return failure.message!;
    }
    return getDefaultMessage(failure);
  }
}
