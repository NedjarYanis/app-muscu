import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../data/exercise_catalog_repository.dart';
import '../data/workout_repository.dart';
import '../domain/workout_models.dart';

const _uuid = Uuid();

/// Bottom sheet allowing users to create or edit a workout program (PPL,
/// Full Body, or custom) and its scheduled days & exercises.
class ProgramEditorSheet extends ConsumerStatefulWidget {
  const ProgramEditorSheet({super.key, this.existing});

  final WorkoutProgram? existing;

  @override
  ConsumerState<ProgramEditorSheet> createState() => _ProgramEditorSheetState();
}

class _ProgramEditorSheetState extends ConsumerState<ProgramEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _dayNameController;
  late final TextEditingController _focusController;
  late List<int> _selectedWeekdays;
  late List<ProgramExerciseTemplate> _selectedExercises;
  bool _saving = false;

  static const _dayLabels = [
    (1, 'Lun'),
    (2, 'Mar'),
    (3, 'Mer'),
    (4, 'Jeu'),
    (5, 'Ven'),
    (6, 'Sam'),
    (7, 'Dim'),
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final firstDay = (existing?.days.isNotEmpty ?? false)
        ? existing!.days.first
        : null;
    _nameController = TextEditingController(
      text: existing?.name ?? 'Mon Programme PPL',
    );
    _descController = TextEditingController(text: existing?.description ?? '');
    _dayNameController = TextEditingController(
      text: firstDay?.name ?? 'Séance A',
    );
    _focusController = TextEditingController(
      text: firstDay?.focusLabel ?? 'Pectoraux & Triceps',
    );
    _selectedWeekdays = [
      ...(firstDay?.scheduledWeekdays ?? [1, 3, 5]),
    ];
    _selectedExercises = [...(firstDay?.exercises ?? const [])];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _dayNameController.dispose();
    _focusController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoute au moins un exercice au programme.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final now = DateTime.now().toIso8601String();
      final existing = widget.existing;
      final editedDay = ProgramDay(
        id: (existing?.days.isNotEmpty ?? false)
            ? existing!.days.first.id
            : _uuid.v4(),
        name: _dayNameController.text.trim(),
        focusLabel: _focusController.text.trim(),
        estimatedMinutes: (_selectedExercises.length * 9).clamp(30, 90),
        scheduledWeekdays: _selectedWeekdays.isEmpty ? [1] : _selectedWeekdays,
        exercises: _selectedExercises,
      );

      final otherDays = (existing?.days.length ?? 0) > 1
          ? existing!.days.skip(1).toList()
          : const <ProgramDay>[];

      final program = WorkoutProgram(
        id: existing?.id ?? _uuid.v4(),
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        isActive: true,
        days: [editedDay, ...otherDays],
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      await ref.read(programsProvider.notifier).upsertProgram(program);
      if (mounted) Navigator.of(context).pop(program);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final catalogAsync = ref.watch(exerciseCatalogProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Form(
          key: _formKey,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Text(
                widget.existing == null
                    ? 'Nouveau programme'
                    : 'Modifier le programme',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du programme',
                  hintText: 'Ex : PPL Hypertrophie',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nom requis.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optionnelle)',
                ),
              ),
              const SizedBox(height: 16),
              Text('Séance principale', style: textTheme.titleSmall),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dayNameController,
                      decoration: const InputDecoration(labelText: 'Nom'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requis.' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _focusController,
                      decoration: const InputDecoration(labelText: 'Focus'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requis.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Jours planifiés', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (dayNum, label) in _dayLabels)
                    FilterChip(
                      label: Text(label),
                      selected: _selectedWeekdays.contains(dayNum),
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfacePill,
                      checkmarkColor: Colors.white,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        color: _selectedWeekdays.contains(dayNum)
                            ? Colors.white
                            : AppColors.inkPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedWeekdays = [..._selectedWeekdays, dayNum]
                              ..sort();
                          } else {
                            _selectedWeekdays = _selectedWeekdays
                                .where((d) => d != dayNum)
                                .toList();
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Exercices (${_selectedExercises.length})',
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              catalogAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Catalogue local indisponible.'),
                data: (catalog) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ex in catalog.take(16))
                      FilterChip(
                        label: Text(ex.nameFr),
                        selected: _selectedExercises.any(
                          (e) => e.exerciseId == ex.id,
                        ),
                        selectedColor: AppColors.accentActionSoft,
                        backgroundColor: AppColors.surfacePill,
                        checkmarkColor: AppColors.accentAction,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              _selectedExercises.any(
                                (e) => e.exerciseId == ex.id,
                              )
                              ? AppColors.accentAction
                              : AppColors.inkPrimary,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedExercises = [
                                ..._selectedExercises,
                                ProgramExerciseTemplate(
                                  exerciseId: ex.id,
                                  exerciseName: ex.nameFr,
                                  defaultWeightKg: ex.barWeightKg > 0
                                      ? ex.barWeightKg
                                      : 20,
                                ),
                              ];
                            } else {
                              _selectedExercises = _selectedExercises
                                  .where((e) => e.exerciseId != ex.id)
                                  .toList();
                            }
                          });
                        },
                      ),
                  ],
                ),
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
                    : const Text('Enregistrer le programme'),
              ),
            ],
          ),
        );
      },
    );
  }
}
