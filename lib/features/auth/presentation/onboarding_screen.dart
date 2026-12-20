import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../data/auth_repository.dart';
import '../domain/user_profile.dart';

/// Morphological onboarding screen captured once after Email sign-up.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController(text: '75');
  final _heightController = TextEditingController(text: '178');
  final _ageController = TextEditingController(text: '24');
  final _bfController = TextEditingController();

  BiologicalSex _sex = BiologicalSex.male;
  FitnessGoal _goal = FitnessGoal.bulk;
  ActivityLevel _activity = ActivityLevel.active;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _bfController.dispose();
    super.dispose();
  }

  double? _parseNumber(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _saving = true);
    try {
      final user = ref.read(authUserProvider).value;
      final now = DateTime.now().toIso8601String();
      final bf = _parseNumber(_bfController.text);

      final profile = UserProfile(
        uid: user?.uid ?? 'local-preview',
        email: user?.email ?? 'local@appmuscu.dev',
        displayName: _nameController.text.trim(),
        weightKg: _parseNumber(_weightController.text)!,
        heightCm: _parseNumber(_heightController.text)!,
        age: int.parse(_ageController.text.trim()),
        sex: _sex,
        bodyFatPercent: bf,
        goal: _goal,
        activityLevel: _activity,
        streakDays: 0,
        basicFitVisits: 0,
        createdAt: now,
        updatedAt: now,
      );

      await ref.read(currentProfileProvider.notifier).saveProfile(profile);
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d\'enregistrer le profil. Réessaie.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.screenX,
            24,
            AppTokens.screenX,
            32,
          ),
          children: [
            Text('Ton profil morphologique', style: textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(
              'Ces données servent à calibrer tes séances et (en Phase 2) ton objectif calorique.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Prénom',
                        hintText: 'Yanis',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Indique ton prénom.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text('Sexe', style: textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final sex in BiologicalSex.values) ...[
                          Expanded(
                            child: _ChoicePill(
                              label: sex.labelFr,
                              selected: _sex == sex,
                              onTap: () => setState(() => _sex = sex),
                            ),
                          ),
                          if (sex != BiologicalSex.values.last)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Poids (kg)',
                            ),
                            validator: (v) {
                              final n = _parseNumber(v ?? '');
                              if (n == null || n < 20 || n > 350) {
                                return '20–350 kg';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Taille (cm)',
                            ),
                            validator: (v) {
                              final n = _parseNumber(v ?? '');
                              if (n == null || n < 80 || n > 250) {
                                return '80–250 cm';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Âge'),
                            validator: (v) {
                              final n = int.tryParse((v ?? '').trim());
                              if (n == null || n < 12 || n > 120) {
                                return '12–120 ans';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _bfController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'BF% (optionnel)',
                              hintText: '15',
                            ),
                            validator: (v) {
                              if ((v ?? '').trim().isEmpty) return null;
                              final n = _parseNumber(v!);
                              if (n == null || n < 2 || n > 70) {
                                return '2–70 %';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Objectif', style: textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final goal in FitnessGoal.values)
                          _ChoicePill(
                            label: goal.labelFr,
                            selected: _goal == goal,
                            onTap: () => setState(() => _goal = goal),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<ActivityLevel>(
                      initialValue: _activity,
                      decoration: const InputDecoration(
                        labelText: 'Niveau d\'activité',
                      ),
                      items: [
                        for (final level in ActivityLevel.values)
                          DropdownMenuItem(
                            value: level,
                            child: Text(level.labelFr),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _activity = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Enregistrer et commencer'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.inkPrimary : AppColors.surfacePill,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
