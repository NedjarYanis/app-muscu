import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/security/byok_key_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_profile.dart';
import '../../workouts/data/workout_repository.dart';

/// Profile & Security tab featuring morphological summary and BYOK Gemini key
/// management (`flutter_secure_storage`, zero keys in Git).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _keyController = TextEditingController();
  bool _savingKey = false;
  bool _obscureKey = true;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _saveGeminiKey() async {
    final value = _keyController.text.trim();
    if (value.isEmpty) return;
    setState(() => _savingKey = true);
    try {
      await ref.read(byokKeyStorageProvider).saveGeminiKey(value);
      _keyController.clear();
      ref.invalidate(hasGeminiKeyProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Clé Gemini enregistrée dans le coffre sécurisé.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _savingKey = false);
    }
  }

  Future<void> _deleteGeminiKey() async {
    setState(() => _savingKey = true);
    try {
      await ref.read(byokKeyStorageProvider).deleteGeminiKey();
      ref.invalidate(hasGeminiKeyProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clé Gemini supprimée de l\'appareil.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingKey = false);
    }
  }

  Future<void> _signOut() async {
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (ready && user != null) {
      await ref.read(authRepositoryProvider).signOut();
    }
    ref.read(localSessionActiveProvider.notifier).setActive(false);
    ref.read(currentProfileProvider.notifier).setLocalDemoProfile(null);
    if (mounted) context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(currentProfileProvider).value;
    final stats = ref.watch(workoutStatsSummaryProvider).value;
    final hasKey = ref.watch(hasGeminiKeyProvider).value ?? false;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.screenX,
          20,
          AppTokens.screenX,
          120,
        ),
        children: [
          Text('Profil', style: textTheme.headlineLarge),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.inkPrimary,
                      child: Text(
                        (profile?.displayName.isNotEmpty ?? false)
                            ? profile!.displayName[0].toUpperCase()
                            : 'U',
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.displayName ?? 'Athlète',
                            style: textTheme.titleLarge,
                          ),
                          Text(
                            profile?.goal.labelFr ?? 'Objectif non défini',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Poids',
                        value:
                            '${(profile?.weightKg ?? 0).toStringAsFixed(1).replaceAll('.', ',')} kg',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(
                        label: 'Taille',
                        value: '${(profile?.heightCm ?? 0).round()} cm',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(
                        label: 'Séances',
                        value: '${stats?.totalWorkouts ?? 0}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.key_rounded,
                      size: 20,
                      color: AppColors.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Clé Gemini (BYOK)',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: hasKey
                            ? AppColors.semanticFeelSoft
                            : AppColors.surfacePill,
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                      ),
                      child: Text(
                        hasKey ? 'Configurée' : 'Locale',
                        style: textTheme.bodySmall?.copyWith(
                          color: hasKey
                              ? AppColors.semanticFeelText
                              : AppColors.inkSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Stockée uniquement sur ton téléphone via Keychain / Keystore. Aucune clé n\'est incluse dans le code ou Git.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _keyController,
                  obscureText: _obscureKey,
                  decoration: InputDecoration(
                    hintText: 'AIza... (optionnelle en Phase 1)',
                    suffixIcon: IconButton(
                      tooltip: _obscureKey ? 'Afficher' : 'Masquer',
                      constraints: const BoxConstraints(
                        minWidth: AppTokens.minTouchTarget,
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      icon: Icon(
                        _obscureKey
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _savingKey ? null : _saveGeminiKey,
                        child: const Text('Enregistrer la clé'),
                      ),
                    ),
                    if (hasKey) ...[
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        tooltip: 'Supprimer la clé',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.semanticAvoidSoft,
                          foregroundColor: AppColors.semanticAvoid,
                          minimumSize: const Size(
                            AppTokens.primaryCtaHeight,
                            AppTokens.primaryCtaHeight,
                          ),
                        ),
                        onPressed: _savingKey ? null : _deleteGeminiKey,
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Budget 0 € · SideStore Safe',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Auth Email/Mot de passe uniquement, Firestore hors-ligne Spark et notifications locales.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      AppTokens.minTouchTarget,
                    ),
                    side: const BorderSide(color: AppColors.borderHairline),
                    foregroundColor: AppColors.semanticAvoidText,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.numeric(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
