import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/security/byok_key_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/data/auth_repository.dart';
import '../data/gemini_nutrition_service.dart';
import '../data/nutrition_repository.dart';
import '../domain/nutrition_models.dart';
import 'manual_food_sheet.dart';

/// Result returned when the user selects or scans a food to add.
class ScannedFoodSelection {
  const ScannedFoodSelection({
    required this.foodItem,
    required this.grams,
    required this.shareToCommunity,
  });

  final FoodItem foodItem;
  final double grams;
  final bool shareToCommunity;
}

enum _ScannerTab { barcode, photoAi, search }

/// Multi-mode Nutrition Scanner modal (Barcode / Gemini Photo AI / OFF Search).
///
/// Strictly manages `MobileScannerController` lifecycle with
/// `WidgetsBindingObserver` and disposes all controllers in `dispose()`.
class FoodScannerSheet extends ConsumerStatefulWidget {
  const FoodScannerSheet({
    super.key,
    required this.meal,
    this.initialTabIndex = 0,
  });

  final MealCategory meal;
  final int initialTabIndex;

  @override
  ConsumerState<FoodScannerSheet> createState() => _FoodScannerSheetState();
}

class _FoodScannerSheetState extends ConsumerState<FoodScannerSheet>
    with WidgetsBindingObserver {
  late _ScannerTab _activeTab;
  late final MobileScannerController _scannerController;
  final _barcodeController = TextEditingController();
  final _searchController = TextEditingController();
  final _gramsController = TextEditingController(text: '100');
  final _imagePicker = ImagePicker();

  Timer? _searchDebounce;
  bool _resolvingBarcode = false;
  String? _lastScannedCode;
  String? _barcodeError;
  String? _missingBarcode;

  bool _analyzingPhoto = false;
  String? _photoError;
  bool _photoMissingKey = false;
  String? _photoConfidenceNote;

  bool _searching = false;
  List<FoodItem> _searchResults = const [];

  FoodItem? _selectedFood;
  bool _shareToCommunity = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _activeTab = _ScannerTab.values[widget.initialTabIndex.clamp(0, 2)];
    _scannerController = MobileScannerController(
      autoStart: _activeTab == _ScannerTab.barcode,
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 800,
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
        BarcodeFormat.qrCode,
      ],
    );
    unawaited(_loadInitialRecents());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_activeTab != _ScannerTab.barcode || _selectedFood != null) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_scannerController.start().catchError((_) {}));
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_scannerController.stop().catchError((_) {}));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    _barcodeController.dispose();
    _searchController.dispose();
    _gramsController.dispose();
    unawaited(_scannerController.dispose());
    super.dispose();
  }

  Future<void> _loadInitialRecents() async {
    final recents = await ref.read(nutritionRepositoryProvider).searchFoods('');
    if (mounted) setState(() => _searchResults = recents);
  }

  void _switchTab(_ScannerTab tab) {
    if (_activeTab == tab) return;
    setState(() {
      _activeTab = tab;
      _barcodeError = null;
      _photoError = null;
      _missingBarcode = null;
    });
    if (tab == _ScannerTab.barcode && _selectedFood == null) {
      unawaited(_scannerController.start().catchError((_) {}));
    } else {
      unawaited(_scannerController.stop().catchError((_) {}));
    }
  }

  void _selectFoodForPortion(FoodItem item, {double? defaultGrams}) {
    final grams = defaultGrams ?? item.servingQuantityG;
    _gramsController.text = grams == grams.roundToDouble()
        ? grams.round().toString()
        : grams.toStringAsFixed(1);
    unawaited(_scannerController.stop().catchError((_) {}));
    setState(() => _selectedFood = item);
  }

  Future<void> _resolveBarcode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty || _resolvingBarcode) return;
    setState(() {
      _resolvingBarcode = true;
      _barcodeError = null;
      _missingBarcode = null;
      _lastScannedCode = code;
    });
    try {
      final ready = ref.read(firebaseReadyProvider);
      final user = ref.read(authUserProvider).value;
      final item = await ref
          .read(nutritionRepositoryProvider)
          .resolveBarcode(
            code,
            uid: user?.uid,
            syncToCloud: ready && user != null,
          );
      if (!mounted) return;
      if (item != null) {
        _selectFoodForPortion(item);
      } else {
        setState(() {
          _missingBarcode = code;
          _barcodeError =
              'Produit introuvable ($code). Essaie la photo IA ou l\'ajout manuel.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _barcodeError =
              'Impossible de vérifier le code-barres pour le moment.';
        });
      }
    } finally {
      if (mounted) setState(() => _resolvingBarcode = false);
    }
  }

  Future<void> _pickAndAnalyzePhoto(ImageSource source) async {
    final hasKey = await ref.read(byokKeyStorageProvider).hasGeminiKey();
    if (!hasKey) {
      if (mounted) {
        setState(() {
          _photoMissingKey = true;
          _photoError = null;
        });
      }
      return;
    }

    XFile? file;
    try {
      file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _photoError = 'Impossible d\'accéder à la photo.');
      }
      return;
    }
    if (file == null || !mounted) return;

    setState(() {
      _analyzingPhoto = true;
      _photoError = null;
      _photoMissingKey = false;
      _photoConfidenceNote = null;
    });

    try {
      final bytes = await file.readAsBytes();
      final draft = await ref
          .read(geminiNutritionServiceProvider)
          .analyzeFoodPhoto(
            imageBytes: bytes,
            barcodeHint: _missingBarcode ?? _lastScannedCode,
          );
      if (!mounted) return;
      setState(() => _photoConfidenceNote = draft.confidenceNote);
      _selectFoodForPortion(draft.foodItem, defaultGrams: draft.suggestedGrams);
    } on MissingByokKeyException {
      if (mounted) setState(() => _photoMissingKey = true);
    } on GeminiNutritionException catch (e) {
      if (mounted) setState(() => _photoError = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _photoError = 'Erreur lors de l\'analyse photo IA.');
      }
    } finally {
      if (mounted) setState(() => _analyzingPhoto = false);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      setState(() => _searching = true);
      try {
        final results = await ref
            .read(nutritionRepositoryProvider)
            .searchFoods(value);
        if (mounted) setState(() => _searchResults = results);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  Future<void> _openManualFallback() async {
    final res = await showModalBottomSheet<ManualFoodSubmission>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          ManualFoodSheet(meal: widget.meal, initialBarcode: _missingBarcode),
    );
    if (res != null && mounted) {
      Navigator.of(context).pop(
        ScannedFoodSelection(
          foodItem: res.foodItem,
          grams: res.grams,
          shareToCommunity: res.shareToCommunity,
        ),
      );
    }
  }

  void _goToProfileByok() {
    Navigator.of(context).pop();
    context.go('/profile');
  }

  void _confirmSelection() {
    final food = _selectedFood;
    if (food == null) return;
    final raw = _gramsController.text.trim().replaceAll(',', '.');
    final grams = (double.tryParse(raw) ?? food.servingQuantityG)
        .clamp(1.0, 5000.0)
        .toDouble();
    Navigator.of(context).pop(
      ScannedFoodSelection(
        foodItem: food,
        grams: grams,
        shareToCommunity: _shareToCommunity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppTokens.screenX,
          4,
          AppTokens.screenX,
          bottomInset + (safeBottom > 0 ? safeBottom : 16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Scanner · ${widget.meal.fullLabelFr}',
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
            const SizedBox(height: 12),
            if (_selectedFood == null) ...[
              _ScannerTabBar(activeTab: _activeTab, onSelect: _switchTab),
              const SizedBox(height: 16),
              Expanded(
                child: switch (_activeTab) {
                  _ScannerTab.barcode => _buildBarcodeTab(textTheme),
                  _ScannerTab.photoAi => _buildPhotoAiTab(textTheme),
                  _ScannerTab.search => _buildSearchTab(textTheme),
                },
              ),
            ] else
              Expanded(child: _buildPortionConfirm(textTheme, _selectedFood!)),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeTab(TextTheme textTheme) {
    return ListView(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          child: Container(
            height: 240,
            color: AppColors.inkPrimary,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  label: 'Viseur caméra pour scanner un code-barres. Place le code-barres dans le cadre ou utilise la saisie manuelle ci-dessous.',
                  child: MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      if (_resolvingBarcode || _selectedFood != null) return;
                      for (final barcode in capture.barcodes) {
                        final value = barcode.rawValue;
                        if (value != null &&
                            value.isNotEmpty &&
                            value != _lastScannedCode) {
                          unawaited(_resolveBarcode(value));
                          break;
                        }
                      }
                    },
                    errorBuilder: (context, error) {
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            child: Text(
                              'Caméra indisponible. Utilise la saisie du code-barres ci-dessous.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 220,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_resolvingBarcode)
                  Container(
                    color: Colors.black.withValues(alpha: 0.45),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        semanticsLabel: 'Recherche du code-barres',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _barcodeController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  labelText: 'Code-barres',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  hintText: 'Saisir un code-barres (ex : 3270190207924)',
                ),
                onSubmitted: _resolveBarcode,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: AppTokens.minTouchTarget,
              height: AppTokens.minTouchTarget,
              child: IconButton.filled(
                tooltip: 'Rechercher le code-barres',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.ctaPrimary,
                  foregroundColor: Colors.white,
                ),
                onPressed: _resolvingBarcode
                    ? null
                    : () => _resolveBarcode(_barcodeController.text),
                icon: const Icon(Icons.search_rounded),
              ),
            ),
          ],
        ),
        if (_barcodeError != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    _barcodeError!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, AppTokens.minTouchTarget),
                        ),
                        onPressed: () => _switchTab(_ScannerTab.photoAi),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Photo IA'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, AppTokens.minTouchTarget),
                          side: const BorderSide(color: AppColors.inkMutedText),
                          shape: const StadiumBorder(),
                          foregroundColor: AppColors.inkPrimary,
                        ),
                        onPressed: _openManualFallback,
                        child: const Text('Manuel'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Résolution économique : cache local → base communautaire → Open Food Facts → Gemini Photo IA.',
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPhotoAiTab(TextTheme textTheme) {
    final hasKeyAsync = ref.watch(hasGeminiKeyProvider);
    if (hasKeyAsync.isLoading && !_photoMissingKey) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.inkPrimary,
          semanticsLabel: 'Vérification de la clé Gemini',
        ),
      );
    }
    final hasKey = hasKeyAsync.value ?? false;
    final showMissingKey = _photoMissingKey || !hasKey;

    if (showMissingKey) {
      return Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfacePill,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.key_rounded,
                  size: 36,
                  color: AppColors.inkPrimary,
                ),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(
                    'Clé Gemini BYOK requise',
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pour analyser un plat ou une étiquette par photo gratuitement, ajoute ta clé Gemini personnelle dans l\'onglet Profil.',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _goToProfileByok,
                  child: const Text('Configurer dans Profil'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfacePill,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.photo_camera_outlined,
                size: 40,
                color: AppColors.inkPrimary,
              ),
              const SizedBox(height: 12),
              Text(
                'Scanner une assiette ou étiquette',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'L\'image est compressée avant envoi à Gemini (Structured Outputs JSON) puis sauvegardée dans la base communautaire.',
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (_analyzingPhoto)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.inkPrimary,
                          semanticsLabel: 'Analyse photo IA en cours',
                        ),
                        SizedBox(height: 12),
                        Text('Analyse nutritionnelle en cours...'),
                      ],
                    ),
                  ),
                )
              else ...[
                ElevatedButton.icon(
                  onPressed: () => _pickAndAnalyzePhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Prendre une photo'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      AppTokens.minTouchTarget,
                    ),
                    side: const BorderSide(color: AppColors.inkMutedText),
                    foregroundColor: AppColors.inkPrimary,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _pickAndAnalyzePhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choisir dans la galerie'),
                ),
              ],
              if (_photoError != null) ...[
                const SizedBox(height: 14),
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    _photoError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.semanticAvoidText,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchTab(TextTheme textTheme) {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            labelText: 'Rechercher un aliment',
            floatingLabelBehavior: FloatingLabelBehavior.never,
            hintText: 'Rechercher (ex : poulet Auchan, skyr, amandes)',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: _onSearchChanged,
        ),
        if (_searching) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(
            minHeight: 2,
            semanticsLabel: 'Recherche d\'aliments en cours',
          ),
        ],
        const SizedBox(height: 12),
        Expanded(
          child: _searchResults.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Aucun aliment récent ou trouvé.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _openManualFallback,
                        child: const Text('Ajouter manuellement'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = _searchResults[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: ExcludeSemantics(
                        child: _FoodThumb(imageUrl: item.imageUrl),
                      ),
                      title: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${item.brand != null ? '${item.brand} · ' : ''}'
                        '${item.caloriesPer100g.round()} kcal / 100 g · '
                        '${item.proteinPer100g.round()}P '
                        '${item.carbsPer100g.round()}G '
                        '${item.fatPer100g.round()}L',
                        semanticsLabel:
                            '${item.brand != null ? '${item.brand}, ' : ''}'
                            '${item.caloriesPer100g.round()} kilocalories pour 100 grammes, '
                            '${item.proteinPer100g.round()} grammes de protéines, '
                            '${item.carbsPer100g.round()} grammes de glucides, '
                            '${item.fatPer100g.round()} grammes de lipides',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(
                          Icons.add_circle_outline_rounded,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                      onTap: () => _selectFoodForPortion(item),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPortionConfirm(TextTheme textTheme, FoodItem item) {
    final parsed = double.tryParse(
      _gramsController.text.trim().replaceAll(',', '.'),
    );
    final grams = (parsed != null && parsed > 0)
        ? parsed
        : item.servingQuantityG;
    final factor = grams / 100.0;

    return ListView(
      children: [
        Row(
          children: [
            _FoodThumb(imageUrl: item.imageUrl, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: textTheme.titleLarge),
                  Text(
                    '${item.brand != null ? '${item.brand} · ' : ''}${item.source.labelFr}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_photoConfidenceNote != null) ...[
          const SizedBox(height: 10),
          Text(
            _photoConfidenceNote!,
            style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
        const SizedBox(height: 20),
        TextField(
          controller: _gramsController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _confirmSelection(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Quantité (g)'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in <double>{100, item.servingQuantityG, 150, 200})
              Semantics(
                button: true,
                excludeSemantics: true,
                label: 'Définir la portion à ${preset.round()} grammes',
                child: ActionChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: AppColors.surfacePill,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  label: Text('${preset.round()} g'),
                  onPressed: () {
                    _gramsController.text = preset.round().toString();
                    setState(() {});
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfacePill,
            borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
          ),
          child: Row(
            children: [
              _MacroPreviewCell(
                label: 'Calories',
                value: '${(item.caloriesPer100g * factor).round()}',
                color: AppColors.inkPrimary,
              ),
              _MacroPreviewCell(
                label: 'Protéines',
                value: '${(item.proteinPer100g * factor).round()} g',
                color: AppColors.semanticFeelText,
              ),
              _MacroPreviewCell(
                label: 'Glucides',
                value: '${(item.carbsPer100g * factor).round()} g',
                color: AppColors.semanticStrainText,
              ),
              _MacroPreviewCell(
                label: 'Lipides',
                value: '${(item.fatPer100g * factor).round()} g',
                color: AppColors.semanticAlignText,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          activeTrackColor: AppColors.semanticFeelText,
          title: Text(
            'Sauvegarder dans la base communautaire',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.inkPrimary),
          ),
          value: _shareToCommunity,
          onChanged: (v) => setState(() => _shareToCommunity = v),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _confirmSelection,
          child: Text('Ajouter au ${widget.meal.fullLabelFr.toLowerCase()}'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() => _selectedFood = null),
          child: const Text('Choisir un autre aliment'),
        ),
      ],
    );
  }
}

class _ScannerTabBar extends StatelessWidget {
  const _ScannerTabBar({required this.activeTab, required this.onSelect});

  final _ScannerTab activeTab;
  final ValueChanged<_ScannerTab> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      (_ScannerTab.barcode, 'Code-barres'),
      (_ScannerTab.photoAi, 'Photo IA'),
      (_ScannerTab.search, 'Recherche'),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        children: [
          for (final (tab, label) in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: activeTab == tab,
                inMutuallyExclusiveGroup: true,
                child: Material(
                  color: activeTab == tab
                      ? AppColors.ctaPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    onTap: () => onSelect(tab),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppTokens.minTouchTarget,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: activeTab == tab
                              ? Colors.white
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MacroPreviewCell extends StatelessWidget {
  const _MacroPreviewCell({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        container: true,
        excludeSemantics: true,
        label: '$label : $value',
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.numeric(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _FoodThumb extends StatelessWidget {
  const _FoodThumb({this.imageUrl, this.size = 48});

  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url != null && url.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CachedNetworkImage(
          imageUrl: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, _) => _placeholder(),
          errorWidget: (_, _, _) => _placeholder(),
        ),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceStudio,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.restaurant_rounded,
        color: AppColors.inkSecondary,
        size: 22,
      ),
    );
  }
}
