import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/date_utils.dart' as CustomDateUtils;
import '../../../../shared/services/theme_service.dart';
import '../../../../shared/widgets/animated_theme_wrapper.dart';
import '../widgets/mood_selector.dart';
import '../providers/hive_mood_providers.dart';

/// 무드 엔트리 입력 페이지
/// 오늘의 기분을 기록하는 메인 화면
class MoodEntryPage extends ConsumerStatefulWidget {
  const MoodEntryPage({super.key});

  @override
  ConsumerState<MoodEntryPage> createState() => _MoodEntryPageState();
}

class _MoodEntryPageState extends ConsumerState<MoodEntryPage> {
  final TextEditingController _memoController = TextEditingController();
  int? _selectedMoodLevel;
  bool _isLoading = false;

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  void _onMoodChanged(int moodLevel) {
    setState(() {
      _selectedMoodLevel = moodLevel;
    });
  }

  Future<void> _saveMoodEntry() async {
    if (_selectedMoodLevel == null) {
      _showSnackBar('기분을 선택해주세요!');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 실제 저장 로직 구현
      final moodEntryNotifier = ref.read(moodEntryNotifierProvider.notifier);
      await moodEntryNotifier.saveMoodEntry(
        moodLevel: _selectedMoodLevel!,
        memo: _memoController.text.trim().isEmpty
            ? null
            : _memoController.text.trim(),
        tags: [], // TODO: 태그 기능 추가
      );

      _showSnackBar('기분이 저장되었습니다! 😊');

      // 입력 초기화
      _memoController.clear();
      setState(() {
        _selectedMoodLevel = null;
      });
    } catch (e) {
      _showSnackBar('저장에 실패했습니다. 다시 시도해주세요.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentMoodGradient = ref.watch(currentMoodGradientProvider);

    return AnimatedThemeWrapper(
      moodLevel: _selectedMoodLevel ?? 0,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: currentMoodGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // 헤더
                  _buildHeader(),

                  const SizedBox(height: 32),

                  // 메인 컨텐츠
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // 무드 선택기 카드
                          MoodSelectorCard(
                            initialMoodLevel: _selectedMoodLevel,
                            onMoodChanged: _onMoodChanged,
                            title: '오늘의 기분은?',
                            subtitle: '마음을 표현해보세요',
                          ),

                          const SizedBox(height: 32),

                          // 메모 입력 카드
                          _buildMemoCard(),

                          const SizedBox(height: 32),

                          // 저장 버튼
                          _buildSaveButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    return Row(
      children: [
        // 날짜
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                CustomDateUtils.DateUtils.formatDateKoreanFull(DateTime.now()),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: currentMoodColor,
                ),
              ),
              Text(
                CustomDateUtils.DateUtils.formatDateWithWeekday(DateTime.now()),
                style: TextStyle(
                  fontSize: 16,
                  color: currentMoodColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),

        // 설정 버튼
        IconButton(
          onPressed: () {
            // TODO: 설정 페이지로 이동
          },
          icon: Icon(Icons.settings, color: currentMoodColor),
        ),
      ],
    );
  }

  Widget _buildMemoCard() {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '한 줄 메모',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: currentMoodColor,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _memoController,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: '오늘 하루는 어땠나요? (선택사항)',
              hintStyle: TextStyle(
                color: currentMoodColor.withValues(alpha: 0.5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: currentMoodColor.withValues(alpha: 0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: currentMoodColor.withValues(alpha: 0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: currentMoodColor, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodShadow = ref.watch(currentMoodShadowProvider);
    final currentMoodBorderRadius = ref.watch(currentMoodBorderRadiusProvider);

    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: currentMoodColor,
        borderRadius: currentMoodBorderRadius,
        boxShadow: currentMoodShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _saveMoodEntry,
          borderRadius: currentMoodBorderRadius,
          child: Center(
            child: _isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '기분 저장하기',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
