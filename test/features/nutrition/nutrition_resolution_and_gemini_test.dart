import 'dart:convert';
import 'dart:typed_data';

import 'package:app_muscu/core/security/byok_key_storage.dart';
import 'package:app_muscu/features/auth/domain/user_profile.dart';
import 'package:app_muscu/features/nutrition/data/gemini_nutrition_service.dart';
import 'package:app_muscu/features/nutrition/data/nutrition_local_store.dart';
import 'package:app_muscu/features/nutrition/data/nutrition_repository.dart';
import 'package:app_muscu/features/nutrition/data/open_food_facts_client.dart';
import 'package:app_muscu/features/nutrition/domain/nutrition_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeByokKeyStorage extends ByokKeyStorage {
  _FakeByokKeyStorage(this._key);
  final String? _key;

  @override
  Future<String?> readGeminiKey() async => _key;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Economic barcode resolution chain', () {
    test('hits local cache without calling Open Food Facts', () async {
      var httpCalls = 0;
      final mockClient = MockClient((_) async {
        httpCalls++;
        return http.Response('{}', 404);
      });

      final store = NutritionLocalStore();
      await store.cacheFood(
        const FoodItem(
          id: '3270190207924',
          barcode: '3270190207924',
          name: 'Brioche Tranchée',
          caloriesPer100g: 340,
          proteinPer100g: 7.9,
          carbsPer100g: 52,
          fatPer100g: 11,
          source: FoodSource.openfoodfacts,
        ),
      );

      final repo = NutritionRepository(
        localStore: store,
        offClient: OpenFoodFactsClient(client: mockClient),
      );

      final resolved = await repo.resolveBarcode('3270190207924');
      expect(resolved, isNotNull);
      expect(resolved!.name, 'Brioche Tranchée');
      expect(httpCalls, 0);
    });

    test('falls back to OFF and populates local cache on miss', () async {
      var httpCalls = 0;
      final mockClient = MockClient((_) async {
        httpCalls++;
        return http.Response(
          jsonEncode({
            'status': 1,
            'product': {
              'code': '20724696',
              'brands': 'Alesto',
              'product_name_fr': 'Amandes',
              'serving_quantity': 30,
              'nutriments': {
                'energy-kcal_100g': 621,
                'proteins_100g': 24.5,
                'carbohydrates_100g': 4.8,
                'fat_100g': 53.3,
              },
            },
          }),
          200,
        );
      });

      final store = NutritionLocalStore();
      final repo = NutritionRepository(
        localStore: store,
        offClient: OpenFoodFactsClient(client: mockClient),
      );

      final first = await repo.resolveBarcode('20724696');
      final second = await repo.resolveBarcode('20724696');
      expect(first?.name, 'Amandes');
      expect(second?.name, 'Amandes');
      expect(httpCalls, 1);
    });
  });

  group('GeminiNutritionService (BYOK + Structured Outputs)', () {
    test(
      'throws MissingByokKeyException without network call when key missing',
      () async {
        var httpCalls = 0;
        final service = GeminiNutritionService(
          keyStorage: _FakeByokKeyStorage(null),
          client: MockClient((_) async {
            httpCalls++;
            return http.Response('{}', 200);
          }),
          compressor: (bytes) async => bytes,
        );

        await expectLater(
          () => service.analyzeFoodPhoto(
            imageBytes: Uint8List.fromList([1, 2, 3]),
          ),
          throwsA(isA<MissingByokKeyException>()),
        );
        await expectLater(
          () => service.askNutritionCoach(
            prompt: 'Idée dîner 500 kcal',
            context: const NutritionPromptContext(
              dailyTargetKcal: 2330,
              consumedKcal: 1830,
              remainingKcal: 500,
              caloriesBurnedKcal: 480,
              consumedProteinG: 130,
              targetProteinG: 175,
              consumedCarbsG: 180,
              targetCarbsG: 230,
              consumedFatG: 50,
              targetFatG: 65,
              goal: FitnessGoal.cut,
              activeMeal: MealCategory.dinner,
              mealTotalsKcal: {
                'breakfast': 420,
                'lunch': 625,
                'dinner': 0,
                'snack': 290,
              },
            ),
          ),
          throwsA(isA<MissingByokKeyException>()),
        );
        expect(httpCalls, 0);
      },
    );

    test(
      'parses Structured Outputs JSON from Interactions API v1 steps',
      () async {
        final service = GeminiNutritionService(
          keyStorage: _FakeByokKeyStorage('fake-byok-key'),
          compressor: (bytes) async => Uint8List.fromList([9, 8, 7]),
          client: MockClient((req) async {
            expect(
              req.url.toString(),
              'https://generativelanguage.googleapis.com/v1/interactions',
            );
            expect(req.headers['x-goog-api-key'], 'fake-byok-key');
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            expect(body['model'], 'gemini-4-hydrogen');
            expect(body['store'], false);
            expect(body['response_format'], isA<Map>());

            return http.Response(
              jsonEncode({
                'id': 'int_1',
                'status': 'completed',
                'steps': [
                  {'type': 'user_input', 'content': []},
                  {
                    'type': 'model_output',
                    'content': [
                      {
                        'type': 'text',
                        'text': jsonEncode({
                          'name': 'Bowl Poulet Riz Avocat',
                          'brand': null,
                          'estimatedGrams': 380,
                          'caloriesPer100g': 164.5,
                          'proteinPer100g': 14.5,
                          'carbsPer100g': 14.7,
                          'fatPer100g': 3.2,
                          'servingSizeLabel': '1 bol (~380 g)',
                          'confidenceNote': 'Estimation visuelle',
                        }),
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }),
        );

        final draft = await service.analyzeFoodPhoto(
          imageBytes: Uint8List.fromList([1, 2, 3, 4]),
        );
        expect(draft.foodItem.name, 'Bowl Poulet Riz Avocat');
        expect(draft.foodItem.source, FoodSource.geminiVision);
        expect(draft.suggestedGrams, 380.0);
        expect(draft.foodItem.caloriesPer100g, 164.5);
        expect(draft.confidenceNote, 'Estimation visuelle');
      },
    );
  });
}
