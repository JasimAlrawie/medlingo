import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../features/dictionary/custom_decks_screen.dart';
import '../../features/dictionary/dictionary_screen.dart';
import '../../features/dictionary/term_detail_screen.dart';
import '../../features/lesson_player/domain/lesson_state.dart';
import '../../features/lesson_player/lesson_player_screen.dart';
import '../../features/lesson_player/session_summary_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/placement_test_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/path/path_screen.dart';
import '../../features/profile/profile_settings_screen.dart';
import '../../features/profile/stats_screen.dart';
import '../../features/review/flashcard_deck_screen.dart';
import '../../features/review/review_hub_screen.dart';
import '../../features/review/root_explorer_screen.dart';
import '../../features/review/speed_blitz_screen.dart';
import '../../features/review/weak_terms_screen.dart';
import '../l10n/app_localizations.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/placement',
        builder: (_, __) => const PlacementTestScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/learn', builder: (_, __) => const PathScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/review',
                builder: (_, __) => const ReviewHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dictionary',
                builder: (_, __) => const DictionaryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/stats', builder: (_, __) => const StatsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfileSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/lesson/:lessonId',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['lessonId']!);
          return LessonPlayerScreen(lessonId: id);
        },
      ),
      GoRoute(
        path: '/lesson-summary',
        builder: (_, state) {
          final args = state.extra as LessonSummaryArgs;
          return SessionSummaryScreen(args: args);
        },
      ),
      GoRoute(
        path: '/flashcards',
        builder: (_, __) => const FlashcardDeckScreen(),
      ),
      GoRoute(
        path: '/blitz',
        builder: (_, __) => const SpeedBlitzScreen(),
      ),
      GoRoute(
        path: '/weak-terms',
        builder: (_, __) => const WeakTermsScreen(),
      ),
      GoRoute(
        path: '/roots',
        builder: (_, __) => const RootExplorerScreen(),
      ),
      GoRoute(
        path: '/term/:termId',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['termId']!);
          return TermDetailScreen(termId: id);
        },
      ),
      GoRoute(
        path: '/decks',
        builder: (_, __) => const CustomDecksScreen(),
      ),
    ],
  );
});

class _MainScaffold extends StatelessWidget {
  const _MainScaffold({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Symbols.route_rounded),
            label: l10n.navLearn,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.style_rounded),
            label: l10n.navReview,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.menu_book_rounded),
            label: l10n.navDictionary,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.bar_chart_rounded),
            label: l10n.navStats,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
