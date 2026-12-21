import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/integrations/spotify/spotify_controller.dart';
import '../../features/nutrition/presentation/nutrition_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/stats_3d/application/stats_3d_controller.dart';
import '../../features/stats_3d/presentation/studio_3d_screen.dart';
import '../../features/workouts/presentation/dashboard_screen.dart';
import '../../features/workouts/presentation/live_workout_screen.dart';
import '../../features/workouts/presentation/workout_hub_screen.dart';

class LocalSessionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setActive(bool value) => state = value;
}

/// Tracks whether the user explicitly chose local offline preview without
/// creating a Firebase anonymous account (strict 0 € / SideStore compliance).
final localSessionActiveProvider = NotifierProvider<LocalSessionNotifier, bool>(
  LocalSessionNotifier.new,
);

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authUserProvider);
  final profileAsync = ref.watch(currentProfileProvider);
  final localSession = ref.watch(localSessionActiveProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    redirect: (context, state) {
      final path = state.uri.path;
      // Handle Spotify OAuth PKCE deep link callback without crashing GoRouter.
      if (state.uri.scheme == 'appmuscu' ||
          state.uri.host == 'spotify-callback' ||
          path == '/spotify-callback') {
        Future.microtask(
          () => ref
              .read(spotifyControllerProvider.notifier)
              .handleAuthCallback(state.uri),
        );
        return '/profile';
      }
      final firebaseUser = authAsync.value;
      final profile = profileAsync.value;
      final isSignedIn = firebaseUser != null || localSession;

      if (!isSignedIn) {
        if (path == '/auth') return null;
        return '/auth';
      }

      final hasProfile = profile != null;
      if (!hasProfile && !localSession && path != '/onboarding') {
        return '/onboarding';
      }

      if (isSignedIn && (path == '/auth')) {
        return hasProfile || localSession ? '/home' : '/onboarding';
      }

      if (hasProfile && path == '/onboarding') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/workout/live',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LiveWorkoutScreen(),
      ),
      GoRoute(
        path: '/studio3d/exercise/:exerciseId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => Studio3dScreen(
          initialExerciseId: state.pathParameters['exerciseId'],
          initialTab: Studio3dTab.exercise3d,
          isStandalone: true,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workout',
                builder: (context, state) => const WorkoutHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/nutrition',
                builder: (context, state) => const NutritionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/studio3d',
                builder: (context, state) {
                  final tabParam = state.uri.queryParameters['tab'];
                  final initialTab = switch (tabParam) {
                    'heatmap' => Studio3dTab.heatmap,
                    'stats' => Studio3dTab.stats,
                    _ => Studio3dTab.exercise3d,
                  };
                  return Studio3dScreen(
                    initialTab: initialTab,
                    initialExerciseId: state.uri.queryParameters['exerciseId'],
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
