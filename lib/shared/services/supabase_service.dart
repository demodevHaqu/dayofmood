import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/errors/failures.dart';
import '../../features/mood_entry/data/models/mood_entry.dart';

/// Supabase 서비스 클래스
/// 백엔드 연동을 위한 서비스
class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  /// Supabase 클라이언트
  SupabaseClient get client => Supabase.instance.client;

  /// 현재 사용자
  User? get currentUser => client.auth.currentUser;

  /// 사용자가 로그인되어 있는지 확인
  bool get isLoggedIn => currentUser != null;

  /// 익명 사용자 ID (로컬 저장)
  String? _anonymousUserId;
  String? get anonymousUserId => _anonymousUserId;

  /// Supabase 초기화
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  /// 익명 사용자 ID 설정
  void setAnonymousUserId(String userId) {
    _anonymousUserId = userId;
  }

  /// 익명 사용자 ID 생성
  String generateAnonymousUserId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    return 'anonymous_$timestamp$random';
  }

  /// 현재 사용자 ID 가져오기 (로그인 사용자 또는 익명 사용자)
  String? getCurrentUserId() {
    if (isLoggedIn) {
      return currentUser!.id;
    }
    return _anonymousUserId;
  }

  /// 무드 엔트리 저장
  Future<MoodEntry> saveMoodEntry(MoodEntry entry) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      final data = {
        'id': entry.id,
        'user_id': userId,
        'mood_level': entry.moodLevel,
        'memo': entry.memo,
        'tags': entry.tags,
        'created_at': entry.createdAt.toIso8601String(),
        'updated_at': entry.updatedAt.toIso8601String(),
      };

      final response = await client
          .from('mood_entries')
          .upsert(data)
          .select()
          .single();

      return _parseMoodEntryFromResponse(response);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to save mood entry: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntry(String id) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      final response = await client
          .from('mood_entries')
          .select()
          .eq('id', id)
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return _parseMoodEntryFromResponse(response);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to get mood entry: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 특정 날짜의 무드 엔트리 조회
  Future<MoodEntry?> getMoodEntryByDate(DateTime date) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      final dateString = date.toIso8601String().split('T')[0];

      final response = await client
          .from('mood_entries')
          .select()
          .eq('user_id', userId)
          .gte('created_at', '$dateString 00:00:00')
          .lte('created_at', '$dateString 23:59:59')
          .maybeSingle();

      if (response == null) return null;
      return _parseMoodEntryFromResponse(response);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to get mood entry by date: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 목록 조회
  Future<List<MoodEntry>> getMoodEntries({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    int? offset,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      var query = client
          .from('mood_entries')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (startDate != null) {
        // TODO: Supabase API 업데이트 필요
        // query = query.filter('created_at', 'gte', startDate.toIso8601String());
      }

      if (endDate != null) {
        // TODO: Supabase API 업데이트 필요
        // query = query.filter('created_at', 'lte', endDate.toIso8601String());
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? 50) - 1);
      }

      final response = await query;
      return response.map((data) => _parseMoodEntryFromResponse(data)).toList();
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to get mood entries: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 업데이트
  Future<MoodEntry> updateMoodEntry(MoodEntry entry) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      final data = {
        'mood_level': entry.moodLevel,
        'memo': entry.memo,
        'tags': entry.tags,
        'updated_at': entry.updatedAt.toIso8601String(),
      };

      final response = await client
          .from('mood_entries')
          .update(data)
          .eq('id', entry.id)
          .eq('user_id', userId)
          .select()
          .single();

      return _parseMoodEntryFromResponse(response);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to update mood entry: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 삭제
  Future<void> deleteMoodEntry(String id) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      await client
          .from('mood_entries')
          .delete()
          .eq('id', id)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to delete mood entry: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 통계 조회
  Future<Map<String, dynamic>> getMoodStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      var query = client.from('mood_entries').select().eq('user_id', userId);

      if (startDate != null) {
        // TODO: Supabase API 업데이트 필요
        // query = query.filter('created_at', 'gte', startDate.toIso8601String());
      }

      if (endDate != null) {
        // TODO: Supabase API 업데이트 필요
        // query = query.filter('created_at', 'lte', endDate.toIso8601String());
      }

      final response = await query;

      if (response.isEmpty) {
        return {
          'total_entries': 0,
          'average_mood': 0.0,
          'mood_distribution': {},
          'top_tags': [],
          'current_streak': 0,
          'longest_streak': 0,
        };
      }

      // 통계 계산
      final totalEntries = response.length;
      final averageMood =
          response.map((e) => e['mood_level'] as int).reduce((a, b) => a + b) /
          totalEntries;

      final moodDistribution = <int, int>{};
      for (final entry in response) {
        final moodLevel = entry['mood_level'] as int;
        moodDistribution[moodLevel] = (moodDistribution[moodLevel] ?? 0) + 1;
      }

      final allTags = <String>[];
      for (final entry in response) {
        final tags = List<String>.from(entry['tags'] ?? []);
        allTags.addAll(tags);
      }

      final tagCounts = <String, int>{};
      for (final tag in allTags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }

      final topTags = tagCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value))
        ..take(5).map((e) => e.key).toList();

      return {
        'total_entries': totalEntries,
        'average_mood': averageMood,
        'mood_distribution': moodDistribution,
        'top_tags': topTags,
        'current_streak': _calculateCurrentStreak(response),
        'longest_streak': _calculateLongestStreak(response),
      };
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to get mood statistics: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// 무드 엔트리 동기화
  Future<void> syncMoodEntries(List<MoodEntry> localEntries) async {
    try {
      final userId = getCurrentUserId();
      if (userId == null) {
        throw const LocalStorageFailure('User ID not found');
      }

      // 로컬 엔트리들을 Supabase에 저장
      for (final entry in localEntries) {
        if (!entry.isSynced) {
          await saveMoodEntry(entry);
        }
      }
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to sync mood entries: ${e.message}');
    } catch (e) {
      throw UnexpectedFailure('Unexpected error: $e');
    }
  }

  /// Supabase 응답을 MoodEntry로 파싱
  MoodEntry _parseMoodEntryFromResponse(Map<String, dynamic> data) {
    return MoodEntry(
      id: data['id'] as String,
      moodLevel: data['mood_level'] as int,
      memo: data['memo'] as String?,
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: DateTime.parse(data['created_at'] as String),
      updatedAt: DateTime.parse(data['updated_at'] as String),
      isSynced: true,
      userId: data['user_id'] as String?,
    );
  }

  /// 현재 연속 기록 계산
  int _calculateCurrentStreak(List<Map<String, dynamic>> entries) {
    if (entries.isEmpty) return 0;

    // 날짜순 정렬
    entries.sort(
      (a, b) => DateTime.parse(
        b['created_at'],
      ).compareTo(DateTime.parse(a['created_at'])),
    );

    int streak = 0;
    DateTime? lastDate;

    for (final entry in entries) {
      final entryDate = DateTime.parse(entry['created_at']);
      final entryDateOnly = DateTime(
        entryDate.year,
        entryDate.month,
        entryDate.day,
      );

      if (lastDate == null) {
        lastDate = entryDateOnly;
        streak = 1;
      } else {
        final daysDifference = lastDate.difference(entryDateOnly).inDays;
        if (daysDifference == 1) {
          streak++;
          lastDate = entryDateOnly;
        } else if (daysDifference > 1) {
          break;
        }
      }
    }

    return streak;
  }

  /// 최장 연속 기록 계산
  int _calculateLongestStreak(List<Map<String, dynamic>> entries) {
    if (entries.isEmpty) return 0;

    // 날짜순 정렬
    entries.sort(
      (a, b) => DateTime.parse(
        b['created_at'],
      ).compareTo(DateTime.parse(a['created_at'])),
    );

    int longestStreak = 0;
    int currentStreak = 0;
    DateTime? lastDate;

    for (final entry in entries) {
      final entryDate = DateTime.parse(entry['created_at']);
      final entryDateOnly = DateTime(
        entryDate.year,
        entryDate.month,
        entryDate.day,
      );

      if (lastDate == null) {
        lastDate = entryDateOnly;
        currentStreak = 1;
      } else {
        final daysDifference = lastDate.difference(entryDateOnly).inDays;
        if (daysDifference == 1) {
          currentStreak++;
          lastDate = entryDateOnly;
        } else if (daysDifference > 1) {
          longestStreak = longestStreak > currentStreak
              ? longestStreak
              : currentStreak;
          currentStreak = 1;
          lastDate = entryDateOnly;
        }
      }
    }

    return longestStreak > currentStreak ? longestStreak : currentStreak;
  }
}
