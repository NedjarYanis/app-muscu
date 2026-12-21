import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../core/ai/gemini_interactions_client.dart';
import '../../../core/security/byok_key_storage.dart';
import '../../auth/domain/user_profile.dart';
import '../domain/nutrition_models.dart';

export '../../../core/ai/gemini_interactions_client.dart'
    show MissingByokKeyException;

/// Thrown when the Gemini API returns an error or invalid nutrition output.
class GeminiNutritionException extends GeminiApiException {
  const GeminiNutritionException(super.message, {super.statusCode});
}

/// Structured result extracted by Gemini from a meal or nutrition label photo.
class ScannedFoodDraft {
  const ScannedFoodDraft({
    required this.foodItem,
    required this.suggestedGrams,
    this.confidenceNote,
  });

  final FoodItem foodItem;
  final double suggestedGrams;
  final String? confidenceNote;
}

/// Compact context payload sent to Gemini for the Nutrition AI prompt bar.
class NutritionPromptContext {
  const NutritionPromptContext({
    required this.dailyTargetKcal,
    required this.consumedKcal,
    required this.remainingKcal,
    required this.caloriesBurnedKcal,
    required this.consumedProteinG,
    required this.targetProteinG,
    required this.consumedCarbsG,
    required this.targetCarbsG,
    required this.consumedFatG,
    required this.targetFatG,
    required this.goal,
    required this.activeMeal,
    required this.mealTotalsKcal,
  });

  final int dailyTargetKcal;
  final double consumedKcal;
  final double remainingKcal;
  final double caloriesBurnedKcal;
  final double consumedProteinG;
  final int targetProteinG;
  final double consumedCarbsG;
  final double targetCarbsG;
  final double consumedFatG;
  final int targetFatG;
  final FitnessGoal goal;
  final MealCategory activeMeal;
  final Map<String, int> mealTotalsKcal;

  Map<String, Object?> toCompactJson() => {
    'objectif_jour_kcal': dailyTargetKcal,
    'consomme_kcal': consumedKcal.round(),
    'restant_kcal': remainingKcal.round(),
    'depense_seance_kcal': caloriesBurnedKcal.round(),
    'proteines_g': '${consumedProteinG.round()}/$targetProteinG',
    'glucides_g': '${consumedCarbsG.round()}/${targetCarbsG.round()}',
    'lipides_g': '${consumedFatG.round()}/$targetFatG',
    'objectif': goal.name,
    'repas_actif': activeMeal.fullLabelFr,
    'totaux_repas_kcal': mealTotalsKcal,
  };
}

typedef ImageCompressor = Future<Uint8List> Function(Uint8List bytes);

/// Client for Gemini Interactions API v1 (`gemini-4-hydrogen`) using the
/// shared [GeminiInteractionsClient] BYOK core (0 € / zero keys in Git).
class GeminiNutritionService {
  GeminiNutritionService({
    ByokKeyStorage? keyStorage,
    GeminiInteractionsClient? apiClient,
    http.Client? client,
    ImageCompressor? compressor,
  }) : assert(
         apiClient != null || keyStorage != null,
         'Provide either apiClient or keyStorage',
       ),
       _apiClient =
           apiClient ??
           GeminiInteractionsClient(keyStorage: keyStorage!, client: client),
       _ownsApiClient = apiClient == null,
       _compressor = compressor ?? _defaultCompress;

  /// Verified current balanced multimodal model from `gemini-api-dev`.
  static const String model = GeminiInteractionsClient.defaultModel;

  static const Map<String, Object?> _foodSchema = {
    'type': 'object',
    'properties': {
      'name': {
        'type': 'string',
        'description': 'Nom court en français du plat ou produit alimentaire.',
      },
      'brand': {
        'type': ['string', 'null'],
        'description': 'Marque si visible, sinon null.',
      },
      'estimatedGrams': {
        'type': 'number',
        'description': 'Poids estimé de la portion visible en grammes.',
      },
      'caloriesPer100g': {
        'type': 'number',
        'description': 'Calories (kcal) pour 100 g.',
      },
      'proteinPer100g': {
        'type': 'number',
        'description': 'Protéines (g) pour 100 g.',
      },
      'carbsPer100g': {
        'type': 'number',
        'description': 'Glucides (g) pour 100 g.',
      },
      'fatPer100g': {
        'type': 'number',
        'description': 'Lipides (g) pour 100 g.',
      },
      'fiberPer100g': {
        'type': ['number', 'null'],
        'description': 'Fibres (g) pour 100 g si connues.',
      },
      'servingSizeLabel': {
        'type': ['string', 'null'],
        'description': 'Libellé de la portion (ex: 1 assiette ~ 350 g).',
      },
      'confidenceNote': {
        'type': ['string', 'null'],
        'description': 'Brève note sur la précision de l\'estimation.',
      },
    },
    'required': [
      'name',
      'estimatedGrams',
      'caloriesPer100g',
      'proteinPer100g',
      'carbsPer100g',
      'fatPer100g',
    ],
  };

  final GeminiInteractionsClient _apiClient;
  final bool _ownsApiClient;
  final ImageCompressor _compressor;

  void dispose() {
    if (_ownsApiClient) {
      _apiClient.dispose();
    }
  }

  static Future<Uint8List> _defaultCompress(Uint8List bytes) async {
    try {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 1024,
        minHeight: 1024,
        quality: 78,
        format: CompressFormat.jpeg,
      );
      if (compressed.isNotEmpty) return compressed;
    } on MissingPluginException {
      // Desktop / unit-test environments may not register native codecs.
    } catch (_) {
      // Keep original image bytes as fallback.
    }
    return bytes;
  }

  /// Extracts calories & macros for 100 g + estimated portion from a photo.
  Future<ScannedFoodDraft> analyzeFoodPhoto({
    required Uint8List imageBytes,
    String? barcodeHint,
  }) async {
    if (!await _apiClient.hasApiKey()) {
      throw const MissingByokKeyException();
    }
    if (imageBytes.isEmpty) {
      throw const GeminiNutritionException('Image vide ou illisible.');
    }

    final compressed = await _compressor(imageBytes);
    final base64Image = base64Encode(compressed);

    final hintLine = (barcodeHint != null && barcodeHint.trim().isNotEmpty)
        ? ' Code-barres associé : ${barcodeHint.trim()}.'
        : '';

    final rawText = await _runInteraction(
      systemInstruction:
          'Tu es un diététicien sportif précis. Analyse la photo (étiquette '
          'nutritionnelle ou assiette) et retourne STRICTEMENT les valeurs '
          'nutritionnelles pour 100 g et le poids estimé de la portion visible '
          'en JSON conforme au schéma fourni.',
      input: [
        {
          'type': 'text',
          'text':
              'Extrais les calories et macronutriments pour 100 g de cet '
              'aliment ou plat.$hintLine',
        },
        {'type': 'image', 'data': base64Image, 'mime_type': 'image/jpeg'},
      ],
      responseSchema: _foodSchema,
    );
    return _parseFoodDraft(rawText, barcodeHint: barcodeHint);
  }

  /// Answers a concise nutrition question using compact daily macro context.
  Future<String> askNutritionCoach({
    required String prompt,
    required NutritionPromptContext context,
  }) async {
    if (!await _apiClient.hasApiKey()) {
      throw const MissingByokKeyException();
    }
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      throw const GeminiNutritionException('Saisis une question nutrition.');
    }

    return _runInteraction(
      systemInstruction:
          'Tu es le coach nutrition d\'App Muscu. Réponds en français, de '
          'façon directe, pratique et concise (4 à 6 lignes max, sans blabla). '
          'Respecte strictement les calories et macros restantes fournies. '
          'Ne donne jamais de diagnostic médical.',
      input: [
        {
          'type': 'text',
          'text':
              'Contexte du jour (JSON compact) : '
              '${jsonEncode(context.toCompactJson())}\n\n'
              'Demande utilisateur : $cleanPrompt',
        },
      ],
    );
  }

  Future<String> _runInteraction({
    required String systemInstruction,
    required List<Map<String, Object?>> input,
    Map<String, Object?>? responseSchema,
  }) async {
    try {
      return await _apiClient.createInteraction(
        model: model,
        systemInstruction: systemInstruction,
        input: input,
        responseSchema: responseSchema,
      );
    } on MissingByokKeyException {
      rethrow;
    } on GeminiApiException catch (e) {
      throw GeminiNutritionException(e.message, statusCode: e.statusCode);
    }
  }

  /// Extracts concatenated text from trailing `model_output` steps in
  /// Gemini Interactions API v1 responses.
  static String? extractOutputText(Map<String, dynamic> interactionJson) =>
      GeminiInteractionsClient.extractOutputText(interactionJson);

  static ScannedFoodDraft _parseFoodDraft(
    String rawJson, {
    String? barcodeHint,
  }) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const GeminiNutritionException('Format nutritionnel invalide.');
    }

    double readClamped(String key, double min, double max, double fallback) {
      final raw = decoded[key];
      final numVal = raw is num
          ? raw.toDouble()
          : (raw is String ? double.tryParse(raw.replaceAll(',', '.')) : null);
      if (numVal == null || !numVal.isFinite) return fallback;
      return double.parse(numVal.clamp(min, max).toDouble().toStringAsFixed(1));
    }

    final name = (decoded['name']?.toString().trim() ?? '');
    if (name.isEmpty) {
      throw const GeminiNutritionException('Nom du plat non détecté.');
    }

    final brandRaw = decoded['brand']?.toString().trim();
    final labelRaw = decoded['servingSizeLabel']?.toString().trim();
    final noteRaw = decoded['confidenceNote']?.toString().trim();
    final fiberRaw = decoded['fiberPer100g'];
    final fiber = fiberRaw is num && fiberRaw.isFinite
        ? double.parse(fiberRaw.clamp(0.0, 100.0).toDouble().toStringAsFixed(1))
        : null;

    final suggestedGrams = readClamped('estimatedGrams', 1.0, 3000.0, 100.0);
    final now = DateTime.now().toIso8601String();
    final cleanBarcode = barcodeHint?.trim().isNotEmpty == true
        ? barcodeHint!.trim()
        : null;
    final id = cleanBarcode ?? 'ai_${const Uuid().v4().substring(0, 12)}';

    final item = FoodItem(
      id: id,
      barcode: cleanBarcode,
      name: name,
      brand: (brandRaw != null && brandRaw.isNotEmpty) ? brandRaw : null,
      servingSizeLabel: (labelRaw != null && labelRaw.isNotEmpty)
          ? labelRaw
          : '${suggestedGrams.round()} g',
      servingQuantityG: suggestedGrams,
      caloriesPer100g: readClamped('caloriesPer100g', 0.0, 950.0, 0.0),
      proteinPer100g: readClamped('proteinPer100g', 0.0, 100.0, 0.0),
      carbsPer100g: readClamped('carbsPer100g', 0.0, 100.0, 0.0),
      fatPer100g: readClamped('fatPer100g', 0.0, 100.0, 0.0),
      fiberPer100g: fiber,
      source: FoodSource.geminiVision,
      verified: false,
      createdAt: now,
      updatedAt: now,
    );

    return ScannedFoodDraft(
      foodItem: item,
      suggestedGrams: suggestedGrams,
      confidenceNote: (noteRaw != null && noteRaw.isNotEmpty) ? noteRaw : null,
    );
  }
}

final geminiNutritionServiceProvider = Provider<GeminiNutritionService>((ref) {
  final service = GeminiNutritionService(
    apiClient: ref.watch(geminiInteractionsClientProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
