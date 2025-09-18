import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/mood_emojis.dart';
import '../../../../core/utils/date_utils.dart' as CustomDateUtils;
import '../../../../shared/services/theme_service.dart';

/// 무드 엔트리 카드 위젯
/// 리스트에서 개별 무드 엔트리를 표시하는 카드
class MoodEntryCard extends ConsumerWidget {
  final int moodLevel;
  final String? memo;
  final DateTime createdAt;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MoodEntryCard({
    super.key,
    required this.moodLevel,
    this.memo,
    required this.createdAt,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: currentMoodBorderRadius,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 헤더 (날짜 + 무드)
                Row(
                  children: [
                    // 날짜
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            CustomDateUtils.DateUtils.formatDateKorean(
                              createdAt,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: currentMoodColor,
                            ),
                          ),
                          Text(
                            CustomDateUtils.DateUtils.formatRelativeTime(
                              createdAt,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: currentMoodColor.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 무드 이모지
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: currentMoodColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Center(
                        child: Text(
                          MoodEmojis.getMoodEmoji(moodLevel),
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 무드 라벨
                Text(
                  MoodEmojis.getMoodLabel(moodLevel),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: currentMoodColor,
                  ),
                ),

                // 메모
                if (memo != null && memo!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    memo!,
                    style: TextStyle(
                      fontSize: 14,
                      color: currentMoodColor.withValues(alpha: 0.8),
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                // 액션 버튼들
                if (onEdit != null || onDelete != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onEdit != null)
                        IconButton(
                          onPressed: onEdit,
                          icon: Icon(
                            Icons.edit,
                            color: currentMoodColor.withValues(alpha: 0.7),
                            size: 20,
                          ),
                        ),
                      if (onDelete != null)
                        IconButton(
                          onPressed: onDelete,
                          icon: Icon(
                            Icons.delete,
                            color: Colors.red.withValues(alpha: 0.7),
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 간단한 무드 엔트리 카드 (메모 없음)
class SimpleMoodEntryCard extends ConsumerWidget {
  final int moodLevel;
  final DateTime createdAt;
  final VoidCallback? onTap;

  const SimpleMoodEntryCard({
    super.key,
    required this.moodLevel,
    required this.createdAt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: currentMoodBorderRadius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 무드 이모지
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: currentMoodColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      MoodEmojis.getMoodEmoji(moodLevel),
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // 날짜와 무드 라벨
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        CustomDateUtils.DateUtils.formatDateKorean(createdAt),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: currentMoodColor,
                        ),
                      ),
                      Text(
                        MoodEmojis.getMoodLabel(moodLevel),
                        style: TextStyle(
                          fontSize: 12,
                          color: currentMoodColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),

                // 화살표
                Icon(
                  Icons.chevron_right,
                  color: currentMoodColor.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 무드 엔트리 그리드 아이템
class MoodEntryGridItem extends ConsumerWidget {
  final int moodLevel;
  final DateTime createdAt;
  final VoidCallback? onTap;

  const MoodEntryGridItem({
    super.key,
    required this.moodLevel,
    required this.createdAt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: currentMoodBorderRadius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 무드 이모지
                Text(
                  MoodEmojis.getMoodEmoji(moodLevel),
                  style: const TextStyle(fontSize: 32),
                ),

                const SizedBox(height: 8),

                // 날짜
                Text(
                  CustomDateUtils.DateUtils.formatDateKorean(createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: currentMoodColor,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 4),

                // 무드 라벨
                Text(
                  MoodEmojis.getMoodLabel(moodLevel),
                  style: TextStyle(
                    fontSize: 10,
                    color: currentMoodColor.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
