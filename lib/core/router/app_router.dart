import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/workouts/presentation/dashboard_screen.dart';
import '../../features/workouts/presentation/live_workout_screen.dart';
import '../../features/workouts/presentation/workout_hub_screen.dart';
import '../theme/app_colors.dart';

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
                builder: (context, state) => const PhasePlaceholderScreen(
                  title: 'Nutrition',
                  phaseLabel: 'Phase 2',
                  subtitle: 'Bilan calorique adaptatif, 4 onglets repas, hydratation et scanner Open Food Facts + Gemini Vision.',
                  icon: Icons.restaurant_rounded,
                  accentColor: AppColors.semanticFeel,
                  accentSoftColor: AppColors.semanticFeelSoft,
                  highlights: [
                    'Objectif dynamique recalculé (Mifflin-St Jeor / EWMA)',
                    '4 repas : Petit-déj., Déjeuner, Dîner, Collation',
                    'Scanner code-barres & photo étiquette IA',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/studio3d',
                builder: (context, state) => const PhasePlaceholderScreen(
                  title: 'Studio 3D',
                  phaseLabel: 'Phase 3',
                  subtitle: 'Laboratoire biomécanique interactif au ralenti 0,5× avec rotation 360° et heatmap de récupération.',
                  icon: Icons.view_in_ar_rounded,
                  accentColor: AppColors.semanticAlign,
                  accentSoftColor: AppColors.semanticAlignSoft,
                  highlights: [
                    'Mannequin 3D sculptural par phases posturales',
                    'Repères À sentir, À éviter et Alignement',
                    'Bascule Exercice 3D ↔ Heatmap Corps',
                  ],
                ),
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
