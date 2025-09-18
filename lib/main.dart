import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'shared/services/theme_service.dart';
import 'shared/services/hive_service.dart';
import 'features/mood_entry/presentation/pages/mood_entry_page.dart';
import 'features/mood_entry/presentation/pages/mood_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive 초기화
  await HiveService.init();

  runApp(const ProviderScope(child: DayOfMoodApp()));
}

class DayOfMoodApp extends ConsumerWidget {
  const DayOfMoodApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(currentThemeProvider);

    return MaterialApp(
      title: 'DayOfMood',
      theme: currentTheme,
      home: const MainNavigationPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigationPage extends ConsumerStatefulWidget {
  const MainNavigationPage({super.key});

  @override
  ConsumerState<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends ConsumerState<MainNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const MoodEntryPage(),
    const MoodListPage(),
    const CalendarPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.sentiment_satisfied),
            label: '오늘',
          ),
          BottomNavigationBarItem(icon: const Icon(Icons.list), label: '기록'),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month),
            label: '캘린더',
          ),
        ],
        selectedItemColor: currentMoodColor,
        unselectedItemColor: currentMoodColor.withValues(alpha: 0.6),
      ),
    );
  }
}

/// 임시 캘린더 페이지
class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMoodColor = ref.watch(currentMoodColorProvider);
    final currentMoodGradient = ref.watch(currentMoodGradientProvider);

    return Container(
      decoration: BoxDecoration(gradient: currentMoodGradient),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month,
                size: 80,
                color: currentMoodColor.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                '캘린더 기능',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: currentMoodColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '곧 구현될 예정입니다!',
                style: TextStyle(
                  fontSize: 16,
                  color: currentMoodColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
