import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/security/byok_key_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../auth/domain/user_profile.dart';
import '../../../integrations/basic_fit/basic_fit_controller.dart';
import '../../../integrations/spotify/spotify_controller.dart';
import '../../../workouts/data/exercise_media_cache.dart';

/// Settings bottom sheet opened by the top-right gear icon on `ProfileScreen`.
///
/// Hosts: morphology summary, Gemini BYOK key, Spotify OAuth PKCE optional
/// Client ID (ZERO client secret), Basic-Fit stats, SideStore notice & sign-out.
class ProfileSettingsSheet extends ConsumerStatefulWidget {
  const ProfileSettingsSheet({super.key});

  @override
  ConsumerState<ProfileSettingsSheet> createState() =>
      _ProfileSettingsSheetState();
}

class _ProfileSettingsSheetState extends ConsumerState<ProfileSettingsSheet> {
  final _keyController = TextEditingController();
  final _spotifyClientIdController = TextEditingController();
  final _spotifyCallbackController = TextEditingController();
  bool _savingKey = false;
  bool _obscureKey = true;
  bool _hydratedSpotify = false;
  bool _clearingCache = false;
  ExerciseCacheStats? _cacheStats;

  @override
  void initState() {
    super.initState();
    _refreshCacheStats();
  }

  Future<void> _refreshCacheStats() async {
    final stats = await ref
        .read(exerciseMediaCacheServiceProvider)
        .computeCacheStats();
    if (mounted) {
      setState(() => _cacheStats = stats);
    }
  }

  Future<void> _clearMediaCache() async {
    setState(() => _clearingCache = true);
    try {
      await ref.read(exerciseMediaCacheServiceProvider).clearCache();
      await _refreshCacheStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cache visuel des exercices vidé.')),
        );
      }
    } finally {
      if (mounted) setState(() => _clearingCache = false);
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _spotifyClientIdController.dispose();
    _spotifyCallbackController.dispose();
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

  Future<void> _saveSpotifyClientId() async {
    await ref
        .read(spotifyControllerProvider.notifier)
        .saveClientId(_spotifyClientIdController.text);
  }

  Future<void> _submitManualSpotifyCallback() async {
    final raw = _spotifyCallbackController.text.trim();
    if (raw.isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    await ref.read(spotifyControllerProvider.notifier).handleAuthCallback(uri);
    _spotifyCallbackController.clear();
  }

  Future<void> _signOut() async {
    final ready = ref.read(firebaseReadyProvider);
    final user = ref.read(authUserProvider).value;
    if (ready && user != null) {
      await ref.read(authRepositoryProvider).signOut();
    }
    ref.read(localSessionActiveProvider.notifier).setActive(false);
    ref.read(currentProfileProvider.notifier).setLocalDemoProfile(null);
    if (mounted) {
      Navigator.of(context).pop();
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(currentProfileProvider).value;
    final hasKey = ref.watch(hasGeminiKeyProvider).value ?? false;
    final spotify = ref.watch(spotifyControllerProvider);
    final basicFit = ref.watch(basicFitControllerProvider);

    if (!_hydratedSpotify && spotify.clientId != null) {
      _hydratedSpotify = true;
      _spotifyClientIdController.text = spotify.clientId!;
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Réglages', style: textTheme.headlineSmall),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    constraints: const BoxConstraints(
                      minWidth: AppTokens.minTouchTarget,
                      minHeight: AppTokens.minTouchTarget,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Morphology summary
              _SettingsSectionCard(
                title: 'Morphologie',
                icon: Icons.person_outline_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _MiniStat(
                            label: 'Poids',
                            value:
                                '${(profile?.weightKg ?? 0).toStringAsFixed(1).replaceAll('.', ',')} kg',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniStat(
                            label: 'Taille',
                            value: '${(profile?.heightCm ?? 0).round()} cm',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniStat(
                            label: 'Âge',
                            value: '${profile?.age ?? 0} ans',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${profile?.sex.labelFr ?? '—'} · ${profile?.goal.labelFr ?? 'Objectif non défini'}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Basic-Fit summary
              _SettingsSectionCard(
                title: 'Basic-Fit',
                icon: Icons.fitness_center_rounded,
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'Visites',
                        value: '${basicFit.visits}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStat(
                        label: 'Streak',
                        value: '${basicFit.streakDays} j',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniStat(
                        label: 'Temps',
                        value: '${basicFit.totalMinutes} min',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Gemini BYOK
              _SettingsSectionCard(
                title: 'Clé Gemini (BYOK)',
                icon: Icons.key_rounded,
                trailingLabel: hasKey ? 'Configurée' : 'Locale',
                trailingActive: hasKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Stockée uniquement sur ton téléphone via Keychain / Keystore. Zéro clé dans Git.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _keyController,
                      obscureText: _obscureKey,
                      decoration: InputDecoration(
                        labelText: 'Clé API Gemini',
                        hintText: 'AIza...',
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _savingKey ? null : _saveGeminiKey,
                            child: const Text('Enregistrer la clé'),
                          ),
                        ),
                        if (hasKey) ...[
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'Supprimer la clé',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.semanticAvoidSoft,
                              foregroundColor: AppColors.semanticAvoidText,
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
              const SizedBox(height: 12),

              // Spotify OAuth PKCE (zero client secret)
              _SettingsSectionCard(
                title: 'Spotify (OAuth PKCE)',
                icon: Icons.music_note_rounded,
                trailingLabel: spotify.isConnected ? 'Connecté' : 'Optionnel',
                trailingActive: spotify.isConnected,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Aucun client secret requis. Les playlists workout fonctionnent dès le Jour 1 par deep link même sans Client ID.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _spotifyClientIdController,
                      decoration: const InputDecoration(
                        labelText: 'Client ID Spotify (optionnel)',
                        hintText: 'Ex : 1a2b3c4d...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saveSpotifyClientId,
                            child: const Text('Sauver ID'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(
                                double.infinity,
                                AppTokens.primaryCtaHeight,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: spotify.isConnected
                                ? () => ref
                                      .read(spotifyControllerProvider.notifier)
                                      .disconnect()
                                : () => ref
                                      .read(spotifyControllerProvider.notifier)
                                      .startPkceAuth(),
                            child: Text(
                              spotify.isConnected ? 'Déconnecter' : 'Connecter',
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!spotify.isConnected && spotify.clientId != null) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _spotifyCallbackController,
                        decoration: InputDecoration(
                          labelText: 'URL de callback Spotify',
                          hintText: 'appmuscu://spotify-callback?code=...',
                          suffixIcon: IconButton(
                            tooltip: 'Valider callback',
                            constraints: const BoxConstraints(
                              minWidth: AppTokens.minTouchTarget,
                              minHeight: AppTokens.minTouchTarget,
                            ),
                            icon: const Icon(Icons.check_rounded),
                            onPressed: _submitManualSpotifyCallback,
                          ),
                        ),
                      ),
                    ],
                    if (spotify.statusMessage != null) ...[
                      const SizedBox(height: 6),
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Text(
                          spotify.statusMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Exercise visual cache management
              _SettingsSectionCard(
                title: 'Cache visuel exercices',
                icon: Icons.storage_rounded,
                trailingLabel: _cacheStats?.formatSizeFr() ?? '—',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _cacheStats == null
                          ? 'Calcul de l\'espace utilisé…'
                          : '${_cacheStats!.fileCount} animation${_cacheStats!.fileCount > 1 ? 's' : ''} distante${_cacheStats!.fileCount > 1 ? 's' : ''} en cache disque (90 j / 400 max). 100 exercices Basic-Fit restent toujours disponibles hors-ligne.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          AppTokens.minTouchTarget,
                        ),
                        side: const BorderSide(color: AppColors.borderHairline),
                        foregroundColor: AppColors.inkPrimary,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _clearingCache ? null : _clearMediaCache,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: Text(
                        _clearingCache ? 'Nettoyage…' : 'Vider le cache visuel',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Budget & Sign-out
              _SettingsSectionCard(
                title: 'Budget 0 € · SideStore Safe',
                icon: Icons.verified_user_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Auth Email/Mot de passe uniquement, Firestore hors-ligne Spark et notifications locales.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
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
        ),
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailingLabel,
    this.trailingActive = false,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? trailingLabel;
  final bool trailingActive;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
        border: Border.all(color: AppColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.inkPrimary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: textTheme.titleSmall)),
              if (trailingLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: trailingActive
                        ? AppColors.semanticFeelSoft
                        : AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Text(
                    trailingLabel!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: trailingActive
                          ? AppColors.semanticFeelText
                          : AppColors.inkSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.numeric(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
