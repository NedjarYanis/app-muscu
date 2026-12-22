import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../stats_3d/domain/models/muscle_group.dart';
import '../../data/exercise_catalog_repository.dart';
import '../../domain/exercise_definition.dart';

/// Normalized Basic-Fit equipment filter pills shared across Studio,
/// Live Workout swap, and Program Editor.
const List<String> kBasicFitEquipmentFilters = [
  'Tous',
  'Machine Basic-Fit',
  'Poulie',
  'Haltères',
  'Barre',
  'Smith Machine',
  'Poids du corps',
  'Accessoires',
];

/// Returns a lightweight vector icon matching a normalized equipment category.
IconData equipmentIconFor(String equipment) => switch (equipment) {
  'Machine Basic-Fit' => Icons.precision_manufacturing_outlined,
  'Poulie' => Icons.swap_vert_rounded,
  'Haltères' => Icons.fitness_center_rounded,
  'Barre' => Icons.horizontal_rule_rounded,
  'Smith Machine' => Icons.view_column_outlined,
  'Poids du corps' => Icons.accessibility_new_rounded,
  'Accessoires' => Icons.sports_gymnastics_rounded,
  _ => Icons.fitness_center_rounded,
};

/// Pure, accent-insensitive catalog filter backed by [ExerciseSearchIndex].
abstract final class ExerciseCatalogFilter {
  static List<ExerciseDefinition> filter({
    required List<ExerciseDefinition> catalog,
    ExerciseSearchIndex? index,
    String query = '',
    String equipment = 'Tous',
    MuscleGroup? muscle,
  }) {
    final activeIndex = index ?? ExerciseSearchIndex.fromExercises(catalog);
    return activeIndex.search(
      query: query,
      equipment: equipment,
      muscle: muscle,
    );
  }
}

/// Opens a virtualized, 60/120 FPS searchable bottom sheet to pick a single
/// exercise from the full 1,323-exercise catalog.
Future<ExerciseDefinition?> showExercisePickerSheet({
  required BuildContext context,
  required List<ExerciseDefinition> catalog,
  ExerciseSearchIndex? index,
  String? selectedExerciseId,
  String title = 'Choisir un exercice',
}) {
  return showModalBottomSheet<ExerciseDefinition>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => ExercisePickerSheet(
      catalog: catalog,
      searchIndex: index,
      title: title,
      selectedIds: selectedExerciseId != null ? {selectedExerciseId} : const {},
    ),
  );
}

/// Opens the virtualized picker in multi-select mode (Program Editor).
Future<Set<String>?> showMultiExercisePickerSheet({
  required BuildContext context,
  required List<ExerciseDefinition> catalog,
  ExerciseSearchIndex? index,
  required Set<String> initialSelectedIds,
  String title = 'Ajouter des exercices',
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => ExercisePickerSheet(
      catalog: catalog,
      searchIndex: index,
      title: title,
      selectedIds: initialSelectedIds,
      multiSelect: true,
    ),
  );
}

/// Zero-lag virtualized picker (`ListView.builder` + fixed `itemExtent: 74`,
/// `150 ms` search debounce, ZERO GIF/image decoding in list rows).
class ExercisePickerSheet extends StatefulWidget {
  const ExercisePickerSheet({
    super.key,
    required this.catalog,
    this.searchIndex,
    this.title = 'Choisir un exercice',
    this.selectedIds = const {},
    this.multiSelect = false,
  });

  final List<ExerciseDefinition> catalog;
  final ExerciseSearchIndex? searchIndex;
  final String title;
  final Set<String> selectedIds;
  final bool multiSelect;

  @override
  State<ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<ExercisePickerSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  late ExerciseSearchIndex _index;
  String _rawInput = '';
  String _query = '';
  String _equipment = 'Tous';
  MuscleGroup? _muscle;
  late Set<String> _draftSelected;

  @override
  void initState() {
    super.initState();
    _draftSelected = {...widget.selectedIds};
    _index =
        widget.searchIndex ?? ExerciseSearchIndex.fromExercises(widget.catalog);
  }

  @override
  void didUpdateWidget(covariant ExercisePickerSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchIndex != null &&
        widget.searchIndex != oldWidget.searchIndex) {
      _index = widget.searchIndex!;
    } else if (widget.catalog != oldWidget.catalog &&
        widget.searchIndex == null) {
      _index = ExerciseSearchIndex.fromExercises(widget.catalog);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _rawInput = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _query = value);
      }
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _rawInput = '';
      _query = '';
      _equipment = 'Tous';
      _muscle = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _index.search(
      query: _query,
      equipment: _equipment,
      muscle: _muscle,
    );
    final hasActiveFilter =
        _rawInput.isNotEmpty || _equipment != 'Tous' || _muscle != null;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(widget.title, style: textTheme.titleLarge),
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
              ),

              // Debounced search pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePill,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  padding: const EdgeInsets.only(left: 14, right: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.inkSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          decoration: const InputDecoration(
                            hintText: 'FR / EN (ex : développé, bench, squat)…',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                            isDense: true,
                          ),
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      if (_rawInput.isNotEmpty)
                        IconButton(
                          tooltip: 'Effacer la recherche',
                          constraints: const BoxConstraints(
                            minWidth: AppTokens.minTouchTarget,
                            minHeight: AppTokens.minTouchTarget,
                          ),
                          onPressed: () {
                            _debounce?.cancel();
                            _searchController.clear();
                            setState(() {
                              _rawInput = '';
                              _query = '';
                            });
                          },
                          icon: const Icon(
                            Icons.cancel_rounded,
                            size: 18,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Equipment filter chips
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: kBasicFitEquipmentFilters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final label = kBasicFitEquipmentFilters[index];
                    final selected = _equipment == label;
                    return _FilterPill(
                      label: label,
                      selected: selected,
                      activeColor: AppColors.inkPrimary,
                      onTap: () => setState(() => _equipment = label),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Muscle group filter chips
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: MuscleGroup.values.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final group = isAll ? null : MuscleGroup.values[index - 1];
                    final label = isAll ? 'Tous muscles' : group!.labelFr;
                    final selected = _muscle == group;
                    return _FilterPill(
                      label: label,
                      selected: selected,
                      activeColor: AppColors.accentAction,
                      compact: true,
                      onTap: () => setState(() => _muscle = group),
                    );
                  },
                ),
              ),

              // Result count row
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Row(
                  children: [
                    Text(
                      '${filtered.length} exercice${filtered.length > 1 ? 's' : ''}',
                      style: AppTypography.numeric(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    if (hasActiveFilter)
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: _clearFilters,
                        child: const Text('Réinitialiser'),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.borderHairline),

              // Strictly recycled virtualized list (fixed itemExtent, ZERO GIFs)
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 36,
                                color: AppColors.inkMuted,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Aucun exercice trouvé.',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: _clearFilters,
                                child: Text(
                                  'Afficher les ${_index.exercises.length} exercices',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        itemExtent: 74,
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final ex = filtered[index];
                          final isSelected = _draftSelected.contains(ex.id);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Material(
                              color: isSelected
                                  ? AppColors.surfacePill
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  if (widget.multiSelect) {
                                    setState(() {
                                      if (isSelected) {
                                        _draftSelected.remove(ex.id);
                                      } else {
                                        _draftSelected.add(ex.id);
                                      }
                                    });
                                  } else {
                                    Navigator.of(context).pop(ex);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfacePill,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          equipmentIconFor(ex.equipment),
                                          size: 20,
                                          color: AppColors.inkPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ex.nameFr,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                    fontWeight: isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: AppColors.inkPrimary,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${ex.equipment} · ${ex.primaryMuscles.join(', ')}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.inkSecondary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ex.isOfflineBundled
                                              ? AppColors.semanticFeelSoft
                                              : AppColors.surfacePill,
                                          borderRadius: BorderRadius.circular(
                                            AppTokens.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          ex.isOfflineBundled
                                              ? 'Hors-ligne'
                                              : 'HD',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: ex.isOfflineBundled
                                                ? AppColors.semanticFeelText
                                                : AppColors.inkSecondary,
                                          ),
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 20,
                                          color: widget.multiSelect
                                              ? AppColors.accentAction
                                              : AppColors.semanticFeelText,
                                        ),
                                      ] else if (widget.multiSelect) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.radio_button_unchecked_rounded,
                                          size: 20,
                                          color: AppColors.inkMuted,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              if (widget.multiSelect) ...[
                const Divider(height: 1, color: AppColors.borderHairline),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ctaPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(
                          double.infinity,
                          AppTokens.primaryCtaHeight,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pop(_draftSelected),
                      child: Text(
                        'Valider (${_draftSelected.length} sélectionné${_draftSelected.length > 1 ? 's' : ''})',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      child: Material(
        color: selected ? activeColor : AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: compact ? 12 : 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : AppColors.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
