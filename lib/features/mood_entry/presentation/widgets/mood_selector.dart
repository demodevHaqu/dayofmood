import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import '../../../../core/constants/mood_emojis.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/services/theme_service.dart';

/// 무드 선택기 위젯
/// 5단계 기분을 선택할 수 있는 인터랙티브 위젯
class MoodSelector extends ConsumerStatefulWidget {
  final int? initialMoodLevel;
  final Function(int moodLevel)? onMoodChanged;
  final bool showLabels;
  final bool showDescriptions;
  final double size;
  final bool enableHapticFeedback;

  const MoodSelector({
    super.key,
    this.initialMoodLevel,
    this.onMoodChanged,
    this.showLabels = true,
    this.showDescriptions = false,
    this.size = 60.0,
    this.enableHapticFeedback = true,
  });

  @override
  ConsumerState<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends ConsumerState<MoodSelector>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  int? _selectedMoodLevel;
  int? _hoveredMoodLevel;

  @override
  void initState() {
    super.initState();
    _selectedMoodLevel = widget.initialMoodLevel;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onMoodSelected(int moodLevel) async {
    if (_selectedMoodLevel == moodLevel) return;

    setState(() {
      _selectedMoodLevel = moodLevel;
    });

    // 햅틱 피드백
    if (widget.enableHapticFeedback) {
      await Vibration.vibrate(duration: 50);
    }

    // 애니메이션 실행
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    // 테마 변경
    ref.read(themeServiceProvider.notifier).changeMoodLevel(moodLevel);

    // 콜백 호출
    widget.onMoodChanged?.call(moodLevel);
  }

  void _onMoodHover(int? moodLevel) {
    setState(() {
      _hoveredMoodLevel = moodLevel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 무드 선택 버튼들
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: MoodEmojis.allMoodLevels.map((moodLevel) {
            final isSelected = _selectedMoodLevel == moodLevel;
            final isHovered = _hoveredMoodLevel == moodLevel;

            return Expanded(
              child: _buildMoodButton(
                moodLevel: moodLevel,
                isSelected: isSelected,
                isHovered: isHovered,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // 선택된 무드 정보
        if (_selectedMoodLevel != null) ...[
          AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Column(
                  children: [
                    // 무드 라벨
                    if (widget.showLabels)
                      Text(
                        MoodEmojis.getMoodLabel(_selectedMoodLevel!),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: currentMoodColor,
                        ),
                      ),

                    const SizedBox(height: 8),

                    // 무드 설명
                    if (widget.showDescriptions)
                      Text(
                        MoodEmojis.getMoodDescription(_selectedMoodLevel!),
                        style: TextStyle(
                          fontSize: 14,
                          color: currentMoodColor.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildMoodButton({
    required int moodLevel,
    required bool isSelected,
    required bool isHovered,
  }) {
    final emoji = MoodEmojis.getMoodEmoji(moodLevel);
    final moodColor = AppColors.getMoodColor(moodLevel);

    return GestureDetector(
      onTap: () => _onMoodSelected(moodLevel),
      onTapDown: (_) => _onMoodHover(moodLevel),
      onTapUp: (_) => _onMoodHover(null),
      onTapCancel: () => _onMoodHover(null),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          final scale = isSelected ? _scaleAnimation.value : 1.0;
          final opacity = isHovered ? 0.8 : 1.0;

          return Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: isSelected
                      ? moodColor.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(widget.size / 2),
                  border: Border.all(
                    color: isSelected ? moodColor : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: moodColor.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    emoji,
                    style: TextStyle(fontSize: widget.size * 0.5),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 간단한 무드 선택기 (라벨 없음)
class SimpleMoodSelector extends StatelessWidget {
  final int? initialMoodLevel;
  final Function(int moodLevel)? onMoodChanged;
  final double size;

  const SimpleMoodSelector({
    super.key,
    this.initialMoodLevel,
    this.onMoodChanged,
    this.size = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    return MoodSelector(
      initialMoodLevel: initialMoodLevel,
      onMoodChanged: onMoodChanged,
      showLabels: false,
      showDescriptions: false,
      size: size,
    );
  }
}

/// 무드 선택기 카드
class MoodSelectorCard extends ConsumerWidget {
  final int? initialMoodLevel;
  final Function(int moodLevel)? onMoodChanged;
  final String? title;
  final String? subtitle;

  const MoodSelectorCard({
    super.key,
    this.initialMoodLevel,
    this.onMoodChanged,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 제목
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: currentMoodColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],

          // 부제목
          if (subtitle != null) ...[
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 14,
                color: currentMoodColor.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],

          // 무드 선택기
          MoodSelector(
            initialMoodLevel: initialMoodLevel,
            onMoodChanged: onMoodChanged,
            showLabels: true,
            showDescriptions: true,
          ),
        ],
      ),
    );
  }
}
