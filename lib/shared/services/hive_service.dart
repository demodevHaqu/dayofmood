import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/mood_entry/data/models/mood_entry.dart';

/// Hive 로컬 저장소 서비스
/// 앱의 로컬 데이터베이스 관리
class HiveService {
  static const String _moodEntriesBoxName = 'mood_entries';
  static const String _settingsBoxName = 'settings';

  static Box<MoodEntry>? _moodEntriesBox;
  static Box<Map>? _settingsBox;

  /// Hive 초기화
  static Future<void> init() async {
    // Hive 초기화
    await Hive.initFlutter();

    // 어댑터 등록
    Hive.registerAdapter(MoodEntryAdapter());

    // 박스 열기
    _moodEntriesBox = await Hive.openBox<MoodEntry>(_moodEntriesBoxName);
    _settingsBox = await Hive.openBox<Map>(_settingsBoxName);

    // 데이터 마이그레이션 (필요시)
    await _migrateData();
  }

  /// 무드 엔트리 박스 가져오기
  static Box<MoodEntry> get moodEntriesBox {
    if (_moodEntriesBox == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
    return _moodEntriesBox!;
  }

  /// 설정 박스 가져오기
  static Box<Map> get settingsBox {
    if (_settingsBox == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
    return _settingsBox!;
  }

  /// 데이터 마이그레이션
  static Future<void> _migrateData() async {
    // 버전 체크 및 데이터 마이그레이션 로직
    final versionData = _settingsBox?.get('version');
    final versionMap = versionData is Map
        ? Map<String, dynamic>.from(versionData)
        : <String, dynamic>{'version': 0};
    final currentVersion = versionMap['version'] as int? ?? 0;
    const targetVersion = 1;

    if (currentVersion < targetVersion) {
      // 마이그레이션 로직
      await _migrateToVersion1();
      await _settingsBox?.put('version', {'version': targetVersion});
    }
  }

  /// 버전 1로 마이그레이션
  static Future<void> _migrateToVersion1() async {
    // 기존 데이터가 있다면 새로운 형식으로 변환
    // 현재는 빈 구현
  }

  /// 박스 닫기
  static Future<void> close() async {
    await _moodEntriesBox?.close();
    await _settingsBox?.close();
  }

  /// 모든 데이터 삭제 (개발/테스트용)
  static Future<void> clearAll() async {
    await _moodEntriesBox?.clear();
    await _settingsBox?.clear();
  }

  /// 박스 크기 가져오기
  static int get moodEntriesCount => _moodEntriesBox?.length ?? 0;
  static int get settingsCount => _settingsBox?.length ?? 0;

  /// 박스 상태 확인
  static bool get isInitialized =>
      _moodEntriesBox != null && _settingsBox != null;
}

/// Hive 서비스 Provider
final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});
