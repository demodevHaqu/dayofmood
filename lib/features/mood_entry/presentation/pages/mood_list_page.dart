import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/mood_emojis.dart';
import '../../../../core/utils/date_utils.dart' as CustomDateUtils;
import '../../../../shared/services/theme_service.dart';
import '../../../../shared/widgets/animated_theme_wrapper.dart';
import '../widgets/mood_entry_card.dart';
import '../providers/hive_mood_providers.dart';

/// 무드 엔트리 목록 페이지
/// 기록된 기분들을 리스트로 보여주는 화면
class MoodListPage extends ConsumerStatefulWidget {
  const MoodListPage({super.key});

  @override
  ConsumerState<MoodListPage> createState() => _MoodListPageState();
}

class _MoodListPageState extends ConsumerState<MoodListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    final moodEntriesNotifier = ref.read(moodEntriesNotifierProvider.notifier);
    await moodEntriesNotifier.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeServiceProvider);
    final currentMoodGradient = ref.watch(currentMoodGradientProvider);
    final moodEntriesAsync = ref.watch(moodEntriesNotifierProvider);

    return AnimatedThemeWrapper(
      moodLevel: themeState.moodLevel,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: currentMoodGradient),
          child: SafeArea(
            child: Column(
              children: [
                // 헤더
                _buildHeader(moodEntriesAsync),

                // 리스트
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    child: _buildMoodList(moodEntriesAsync),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<List<dynamic>> moodEntriesAsync) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          // 제목
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '기분 기록',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: currentMoodColor,
                  ),
                ),
                Text(
                  moodEntriesAsync.when(
                    data: (entries) => '${entries.length}개의 기록',
                    loading: () => '로딩 중...',
                    error: (_, __) => '오류 발생',
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    color: currentMoodColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // 필터 버튼
          IconButton(
            onPressed: () {
              _showFilterDialog();
            },
            icon: Icon(Icons.filter_list, color: currentMoodColor),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodList(AsyncValue<List<dynamic>> moodEntriesAsync) {
    return moodEntriesAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MoodEntryCard(
                moodLevel: entry.moodLevel,
                memo: entry.memo,
                createdAt: entry.createdAt,
                onTap: () {
                  _showMoodDetail(entry);
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              '데이터를 불러오는데 실패했습니다',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _refreshData, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sentiment_neutral,
            size: 80,
            color: currentMoodColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '아직 기록된 기분이 없어요',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: currentMoodColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '첫 번째 기분을 기록해보세요!',
            style: TextStyle(
              fontSize: 14,
              color: currentMoodColor.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('필터', style: TextStyle(color: currentMoodColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('전체'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 필터 적용
              },
            ),
            ListTile(
              title: const Text('이번 주'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 필터 적용
              },
            ),
            ListTile(
              title: const Text('이번 달'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 필터 적용
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMoodDetail(dynamic entry) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          CustomDateUtils.DateUtils.formatDateKoreanFull(entry.createdAt),
          style: TextStyle(color: currentMoodColor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  MoodEmojis.getMoodEmoji(entry.moodLevel),
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Text(
                  MoodEmojis.getMoodLabel(entry.moodLevel),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: currentMoodColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (entry.memo != null && entry.memo.isNotEmpty) ...[
              Text(
                '메모',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: currentMoodColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.memo,
                style: TextStyle(
                  fontSize: 14,
                  color: currentMoodColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('닫기', style: TextStyle(color: currentMoodColor)),
          ),
        ],
      ),
    );
  }
}
