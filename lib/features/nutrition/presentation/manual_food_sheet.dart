import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/nutrition_models.dart';

/// Result returned when the user saves a manual food entry.
class ManualFoodSubmission {
  const ManualFoodSubmission({
    required this.foodItem,
    required this.grams,
    required this.shareToCommunity,
  });

  final FoodItem foodItem;
  final double grams;
  final bool shareToCommunity;
}

/// Clean Apple Kinetic bottom sheet to add a custom food item manually.
class ManualFoodSheet extends StatefulWidget {
  const ManualFoodSheet({
    super.key,
    required this.meal,
    this.initialBarcode,
    this.initialName,
  });

  final MealCategory meal;
  final String? initialBarcode;
  final String? initialName;

  @override
  State<ManualFoodSheet> createState() => _ManualFoodSheetState();
}

class _ManualFoodSheetState extends State<ManualFoodSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _brandController = TextEditingController();
  final _gramsController = TextEditingController(text: '100');
  final _kcalController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  bool _shareToCommunity = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _gramsController.dispose();
    _kcalController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  double? _parseNum(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final val = double.tryParse(normalized);
    if (val == null || !val.isFinite || val < 0) return null;
    return val;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final grams = _parseNum(_gramsController.text) ?? 100.0;
    final kcalPortion = _parseNum(_kcalController.text) ?? 0.0;
    final pPortion = _parseNum(_proteinController.text) ?? 0.0;
    final cPortion = _parseNum(_carbsController.text) ?? 0.0;
    final fPortion = _parseNum(_fatController.text) ?? 0.0;

    final safeGrams = grams > 0 ? grams : 100.0;
    final to100 = 100.0 / safeGrams;
    final now = DateTime.now().toIso8601String();
    final barcode = widget.initialBarcode?.trim().isNotEmpty == true
        ? widget.initialBarcode!.trim()
        : null;
    final id = barcode ?? 'man_${const Uuid().v4().substring(0, 12)}';

    final item = FoodItem(
      id: id,
      barcode: barcode,
      name: _nameController.text.trim(),
      brand: _brandController.text.trim().isEmpty
          ? null
          : _brandController.text.trim(),
      servingSizeLabel: '${safeGrams.round()} g',
      servingQuantityG: safeGrams,
      caloriesPer100g: double.parse(
        (kcalPortion * to100).clamp(0.0, 950.0).toStringAsFixed(1),
      ),
      proteinPer100g: double.parse(
        (pPortion * to100).clamp(0.0, 100.0).toStringAsFixed(1),
      ),
      carbsPer100g: double.parse(
        (cPortion * to100).clamp(0.0, 100.0).toStringAsFixed(1),
      ),
      fatPer100g: double.parse(
        (fPortion * to100).clamp(0.0, 100.0).toStringAsFixed(1),
      ),
      source: FoodSource.manual,
      createdAt: now,
      updatedAt: now,
    );

    Navigator.of(context).pop(
      ManualFoodSubmission(
        foodItem: item,
        grams: safeGrams,
        shareToCommunity: _shareToCommunity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenX,
        8,
        AppTokens.screenX,
        bottomInset + (safeBottom > 0 ? safeBottom : 24),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Ajouter · ${widget.meal.fullLabelFr}',
                        style: textTheme.headlineMedium,
                      ),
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
              if (widget.initialBarcode != null &&
                  widget.initialBarcode!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Code-barres : ${widget.initialBarcode}',
                  style: textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nom de l\'aliment ou du plat',
                  hintText: 'Ex : Bowl poulet riz avocat',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Indique un nom.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _brandController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Marque (optionnel)',
                        hintText: 'Ex : Carrefour',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _gramsController,
                      textInputAction: TextInputAction.next,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Portion (g)',
                      ),
                      validator: (v) {
                        final val = _parseNum(v ?? '');
                        if (val == null || val <= 0) {
                          return 'Saisis une portion > 0 g.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kcalController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Calories de la portion (kcal)',
                  hintText: 'Ex : 420',
                ),
                validator: (v) {
                  final val = _parseNum(v ?? '');
                  if (val == null) return 'Indique les kcal.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _proteinController,
                      textInputAction: TextInputAction.next,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Protéines (g)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _carbsController,
                      textInputAction: TextInputAction.next,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Glucides (g)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _fatController,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Lipides (g)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: AppColors.semanticFeelText,
                title: Text(
                  'Partager dans la base communautaire',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkPrimary,
                  ),
                ),
                subtitle: Text(
                  'Évite de rescanner ce produit à l\'avenir.',
                  style: textTheme.bodySmall,
                ),
                value: _shareToCommunity,
                onChanged: (v) => setState(() => _shareToCommunity = v),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                child: Text(
                  'Ajouter au ${widget.meal.fullLabelFr.toLowerCase()}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
