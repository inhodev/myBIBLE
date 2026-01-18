import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mybible/data/database.dart';
import 'package:mybible/ui/common/theme.dart';
import 'package:mybible/ui/home/home_screen.dart';
import 'package:mybible/ui/reading/reading_screen.dart';
import 'package:mybible/ui/search/search_screen.dart';
import 'package:mybible/ui/plans/plans_screen.dart';
import 'package:mybible/ui/plans/plan_detail_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main.g.dart';

@Riverpod(keepAlive: true)
AppDatabase database(Ref ref) {
  return AppDatabase();
}

void main() {
  runApp(
    const ProviderScope(
      child: MyBibleApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/read/:bookId/:chapterNum',
      builder: (context, state) {
        final bookId = int.parse(state.pathParameters['bookId']!);
        final chapterNum = int.parse(state.pathParameters['chapterNum']!);
        return ReadingScreen(bookId: bookId, chapterNum: chapterNum);
      },
    ),
    GoRoute(
      path: '/plans',
      builder: (context, state) => const PlansScreen(),
      routes: [
        GoRoute(
          path: ':planId',
          builder: (context, state) {
             final planId = int.parse(state.pathParameters['planId']!);
             return PlanDetailScreen(planId: planId);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);

class MyBibleApp extends ConsumerWidget {
  const MyBibleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    
    // Default valid values
    var themeMode = ThemeMode.system;
    var light = lightTheme;
    var dark = darkTheme;

    if (settingsAsync.hasValue) {
      final settings = settingsAsync.value!;
      switch (settings.themeModeIndex) {
        case 1: // Light
          themeMode = ThemeMode.light;
          break;
        case 2: // Dark
          themeMode = ThemeMode.dark;
          break;
        case 3: // Sepia (Treat as a custom light theme, override dark to sepia too just in case)
          themeMode = ThemeMode.light; 
          light = sepiaTheme;
          // dark = sepiaTheme; // Optional: Force sepia even if system is dark, though themeMode.light handles it.
          break;
        case 0: // System
        default:
          themeMode = ThemeMode.system;
          break;
      }
    }

    return MaterialApp.router(
      title: '나의 성경',
      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
