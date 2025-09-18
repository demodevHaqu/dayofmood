import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/theme_utils.dart';

/// 무드에 따라 테마가 동적으로 변하는 래퍼 위젯
/// 앱 전체에서 사용되는 공통 위젯
class AnimatedThemeWrapper extends StatefulWidget {
  final int moodLevel;
  final Widget child;
  final bool isDark;
  final Duration? animationDuration;
  final Curve? animationCurve;

  const AnimatedThemeWrapper({
    super.key,
    required this.moodLevel,
    required this.child,
    this.isDark = false,
    this.animationDuration,
    this.animationCurve,
  });

  @override
  State<AnimatedThemeWrapper> createState() => _AnimatedThemeWrapperState();
}

class _AnimatedThemeWrapperState extends State<AnimatedThemeWrapper>
    with TickerProviderStateMixin {
  late AnimationController _themeController;
  late AnimationController _colorController;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    // 테마 전환 애니메이션 컨트롤러
    _themeController = AnimationController(
      duration:
          widget.animationDuration ??
          ThemeUtils.createMoodAnimationDuration(widget.moodLevel),
      vsync: this,
    );

    // 색상 전환 애니메이션 컨트롤러
    _colorController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // 색상 애니메이션
    _colorAnimation =
        ColorTween(
          begin: AppColors.getMoodColor(0), // 기본 색상
          end: AppColors.getMoodColor(widget.moodLevel),
        ).animate(
          CurvedAnimation(
            parent: _colorController,
            curve:
                widget.animationCurve ??
                ThemeUtils.createMoodCurve(widget.moodLevel),
          ),
        );

    // 스케일 애니메이션
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _themeController, curve: Curves.elasticOut),
    );

    // 애니메이션 시작
    _startAnimations();
  }

  void _startAnimations() {
    _colorController.forward();
    _themeController.forward().then((_) {
      _themeController.reverse();
    });
  }

  @override
  void didUpdateWidget(AnimatedThemeWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.moodLevel != widget.moodLevel) {
      _updateAnimations();
    }
  }

  void _updateAnimations() {
    // 새로운 색상으로 애니메이션 업데이트
    _colorAnimation =
        ColorTween(
          begin: _colorAnimation.value,
          end: AppColors.getMoodColor(widget.moodLevel),
        ).animate(
          CurvedAnimation(
            parent: _colorController,
            curve:
                widget.animationCurve ??
                ThemeUtils.createMoodCurve(widget.moodLevel),
          ),
        );

    // 애니메이션 재시작
    _colorController.reset();
    _colorController.forward();
    _themeController.reset();
    _themeController.forward().then((_) {
      _themeController.reverse();
    });
  }

  @override
  void dispose() {
    _themeController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_colorAnimation, _scaleAnimation]),
      builder: (context, child) {
        final theme = ThemeUtils.createMoodTheme(
          widget.moodLevel,
          isDark: widget.isDark,
        );

        return Theme(
          data: theme,
          child: Container(
            decoration: BoxDecoration(
              gradient: ThemeUtils.createMoodGradient(
                widget.moodLevel,
                isDark: widget.isDark,
              ),
            ),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// 무드별 색상 전환 애니메이션 위젯
class MoodColorTransition extends StatefulWidget {
  final int moodLevel;
  final Widget child;
  final Duration duration;
  final Curve curve;

  const MoodColorTransition({
    super.key,
    required this.moodLevel,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  });

  @override
  State<MoodColorTransition> createState() => _MoodColorTransitionState();
}

class _MoodColorTransitionState extends State<MoodColorTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _colorAnimation = ColorTween(
      begin: AppColors.getMoodColor(0),
      end: AppColors.getMoodColor(widget.moodLevel),
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    _controller.forward();
  }

  @override
  void didUpdateWidget(MoodColorTransition oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.moodLevel != widget.moodLevel) {
      _colorAnimation = ColorTween(
        begin: _colorAnimation.value,
        end: AppColors.getMoodColor(widget.moodLevel),
      ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(color: _colorAnimation.value, child: widget.child);
      },
    );
  }
}

/// 무드별 그라데이션 배경 위젯
class MoodGradientBackground extends StatelessWidget {
  final int moodLevel;
  final Widget child;
  final bool isDark;

  const MoodGradientBackground({
    super.key,
    required this.moodLevel,
    required this.child,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: ThemeUtils.createMoodGradient(moodLevel, isDark: isDark),
      ),
      child: child,
    );
  }
}

/// 무드별 그림자 효과 위젯
class MoodShadowWrapper extends StatelessWidget {
  final int moodLevel;
  final Widget child;
  final double elevation;

  const MoodShadowWrapper({
    super.key,
    required this.moodLevel,
    required this.child,
    this.elevation = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: ThemeUtils.createMoodShadow(moodLevel),
        borderRadius: ThemeUtils.createMoodBorderRadius(moodLevel),
      ),
      child: child,
    );
  }
}
