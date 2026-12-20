import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../data/auth_repository.dart';
import '../domain/user_profile.dart';

/// Email + Password authentication screen (Apple Kinetic minimal style).
///
/// Strict 0 € / SideStore compliance:
/// NO Sign in with Apple, NO anonymous Firebase account, NO iCloud.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final firebaseReady = ref.read(firebaseReadyProvider);
    if (!firebaseReady) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Firebase n\'est pas encore actif sur cet appareil. Active Email/Mot de passe dans la console Firebase ou utilise le mode local.';
      });
      return;
    }

    try {
      final repo = ref.read(authRepositoryProvider);
      if (_isSignUp) {
        await repo.signUpWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await repo.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      if (mounted) {
        ref.read(localSessionActiveProvider.notifier).setActive(false);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = _mapAuthError(e.code);
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Impossible de se connecter pour le moment.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _enterLocalMode() {
    final now = DateTime.now().toIso8601String();
    ref
        .read(currentProfileProvider.notifier)
        .setLocalDemoProfile(
          UserProfile(
            uid: 'local-preview',
            email: 'local@appmuscu.dev',
            displayName: 'Yanis',
            weightKg: 76.0,
            heightCm: 178.0,
            age: 24,
            sex: BiologicalSex.male,
            goal: FitnessGoal.bulk,
            activityLevel: ActivityLevel.active,
            streakDays: 14,
            basicFitVisits: 12,
            createdAt: now,
            updatedAt: now,
          ),
        );
    ref.read(localSessionActiveProvider.notifier).setActive(true);
    context.go('/home');
  }

  String _mapAuthError(String code) {
    return switch (code) {
      'invalid-email' => 'Adresse email invalide.',
      'user-not-found' ||
      'invalid-credential' ||
      'wrong-password' => 'Email ou mot de passe incorrect.',
      'email-already-in-use' => 'Un compte existe déjà avec cet email.',
      'weak-password' => 'Mot de passe trop court (6 caractères minimum).',
      'operation-not-allowed' =>
        'Active la connexion Email + Mot de passe dans Firebase Console.',
      'network-request-failed' => 'Réseau indisponible. Réessaie en ligne.',
      _ => 'Erreur d\'authentification ($code).',
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.screenX,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.inkPrimary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.fitness_center_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isSignUp ? 'Créer un compte' : 'Bonjour',
                    style: textTheme.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSignUp
                        ? 'Enregistre tes séances, ta progression et tes programmes hors-ligne.'
                        : 'Connecte-toi avec ton email pour retrouver tes séances.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'prenom@exemple.fr',
                            ),
                            validator: (value) {
                              final v = value?.trim() ?? '';
                              if (v.isEmpty || !v.contains('@')) {
                                return 'Saisis une adresse email valide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            autofillHints: [
                              _isSignUp
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Afficher le mot de passe'
                                    : 'Masquer le mot de passe',
                                constraints: const BoxConstraints(
                                  minWidth: AppTokens.minTouchTarget,
                                  minHeight: AppTokens.minTouchTarget,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.inkSecondary,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return 'Minimum 6 caractères.';
                              }
                              return null;
                            },
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Semantics(
                              container: true,
                              liveRegion: true,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.semanticAvoidSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.semanticAvoidText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isSignUp
                                        ? 'Créer mon compte'
                                        : 'Se connecter',
                                  ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () => setState(() {
                                    _isSignUp = !_isSignUp;
                                    _errorMessage = null;
                                  }),
                            child: Text(
                              _isSignUp
                                  ? 'Déjà inscrit ? Se connecter'
                                  : 'Pas encore de compte ? S\'inscrire',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: _enterLocalMode,
                      icon: const Icon(
                        Icons.offline_bolt_outlined,
                        color: AppColors.accentAction,
                        size: 20,
                      ),
                      label: Text(
                        'Continuer en mode local (hors-ligne)',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.accentActionText,
                        ),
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
}
