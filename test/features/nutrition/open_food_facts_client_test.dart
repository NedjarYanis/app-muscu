import 'dart:convert';

import 'package:app_muscu/features/nutrition/data/open_food_facts_client.dart';
import 'package:app_muscu/features/nutrition/domain/nutrition_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OpenFoodFactsClient real French product schemas', () {
    test('parses Carrefour Brioche Tranchée (3270190207924)', () async {
      final mockClient = MockClient((req) async {
        expect(req.url.host, 'world.openfoodfacts.org');
        expect(req.url.path, '/api/v2/product/3270190207924.json');
        expect(req.headers['User-Agent'], contains('AppMuscu'));
        return http.Response(
          jsonEncode({
            'status': 1,
            'product': {
              'code': '3270190207924',
              'brands': 'Carrefour',
              'product_name': 'Brioche Tranchée',
              'product_name_fr': 'Brioche Tranchée',
              'quantity': '500 g',
              'serving_quantity': 56,
              'serving_size': '56g',
              'image_front_small_url': 'https://images.openfoodfacts.org/images/products/327/019/020/7924/front_en.118.200.jpg',
              'nutriments': {
                'energy-kcal_100g': 340,
                'proteins_100g': 7.9,
                'carbohydrates_100g': 52,
                'fat_100g': 11,
                'fiber_100g': 2.3,
                'sugars_100g': 12,
                'salt_100g': 0.96,
              },
            },
          }),
          200,
        );
      });

      final client = OpenFoodFactsClient(client: mockClient);
      final item = await client.fetchByBarcode('3270190207924');
      expect(item, isNotNull);
      expect(item!.name, 'Brioche Tranchée');
      expect(item.brand, 'Carrefour');
      expect(item.servingQuantityG, 56.0);
      expect(item.caloriesPer100g, 340.0);
      expect(item.proteinPer100g, 7.9);
      expect(item.carbsPer100g, 52.0);
      expect(item.fatPer100g, 11.0);
      expect(item.source, FoodSource.openfoodfacts);

      final portion = item.toEntryForGrams(
        56.0,
        entryId: 'e1',
        loggedAt: '2026-12-21T08:00:00Z',
      );
      expect(portion.calories, closeTo(190.4, 0.2));
    });

    test(
      'parses Leclerc Marque Repère (3564700011270) and Lidl Alesto (20724696)',
      () {
        final leclerc = OpenFoodFactsClient.parseProductJson({
          'code': '3564700011270',
          'brands': 'Marque Repère, Tokapi',
          'product_name_fr': 'Noix de cajou',
          'serving_quantity': 25,
          'serving_size': '25 g',
          'nutriments': {
            'energy-kcal_100g': 613,
            'proteins_100g': 19,
            'carbohydrates_100g': 22,
            'fat_100g': 49,
            'fiber_100g': 3.8,
          },
        });
        expect(leclerc!.name, 'Noix de cajou');
        expect(leclerc.servingQuantityG, 25.0);
        expect(leclerc.caloriesPer100g, 613.0);

        final lidl = OpenFoodFactsClient.parseProductJson({
          'code': '20724696',
          'brands': 'Alesto',
          'product_name': 'Amandes décortiquées',
          'product_name_fr': 'Amandes',
          'serving_quantity': 30,
          'serving_size': '30 g',
          'nutriments': {
            'energy-kcal_100g': 621,
            'proteins_100g': 24.5,
            'carbohydrates_100g': 4.8,
            'fat_100g': 53.3,
            'fiber_100g': 12.1,
          },
        });
        expect(lidl!.name, 'Amandes');
        expect(lidl.brand, 'Alesto');
        expect(lidl.proteinPer100g, 24.5);
      },
    );

    test('searches Auchan products via Search-a-licious', () async {
      final mockClient = MockClient((req) async {
        expect(req.url.host, 'search.openfoodfacts.org');
        expect(req.url.path, '/search');
        expect(req.url.queryParameters['langs'], 'fr');
        return http.Response(
          jsonEncode({
            'hits': [
              {
                'code': '0203766052416',
                'product_name': 'Poulet rôti auchan',
                'nutriments': {
                  'energy-kcal_100g': 171.0,
                  'energy-kj_100g': 733.8,
                  'fat_100g': 8.3,
                  'carbohydrates_100g': 0.3,
                  'proteins_100g': 24.8,
                },
                'image_front_small_url': 'https://images.openfoodfacts.org/images/products/020/376/605/2416/front_fr.3.200.jpg',
              },
            ],
          }),
          200,
        );
      });

      final client = OpenFoodFactsClient(client: mockClient);
      final hits = await client.searchProducts('poulet auchan');
      expect(hits.length, 1);
      expect(hits.first.codeOrId, '0203766052416');
      expect(hits.first.proteinPer100g, 24.8);
    });

    test('handles 404, missing kcal (kJ fallback), string serving, and empty payloads', () async {
      final mock404 = MockClient((_) async => http.Response('Not Found', 404));
      final client = OpenFoodFactsClient(client: mock404);
      expect(await client.fetchByBarcode('3560070462841'), isNull);
      expect(await client.fetchByBarcode('12'), isNull);

      final kjOnly = OpenFoodFactsClient.parseProductJson({
        'code': '99999999',
        'product_name': 'Yaourt Nature',
        'brands': ['Auchan'],
        'serving_quantity': '125,5',
        'nutriments': {
          'energy-kj_100g': 418.4,
          'proteins_100g': 5,
          'carbohydrates_100g': 4,
          'fat_100g': -2,
        },
      });
      expect(kjOnly, isNotNull);
      expect(kjOnly!.caloriesPer100g, closeTo(100.0, 0.2));
      expect(kjOnly.servingQuantityG, 125.5);
      expect(kjOnly.fatPer100g, 0.0);
      expect(kjOnly.brand, 'Auchan');

      final macroFallback = OpenFoodFactsClient.parseProductJson({
        'code': '88888888',
        'generic_name_fr': 'Skyr nature',
        'nutriments': {
          'proteins_100g': 10,
          'carbohydrates_100g': 4,
          'fat_100g': 0,
        },
      });
      expect(macroFallback!.caloriesPer100g, 56.0);

      final empty = OpenFoodFactsClient.parseProductJson({'nutriments': {}});
      expect(empty, isNull);
    });
  });
}

extension on FoodItem {
  String get codeOrId => barcode ?? id;
}
