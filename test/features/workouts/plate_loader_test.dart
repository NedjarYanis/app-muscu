import 'package:app_muscu/features/workouts/domain/plate_loader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlateLoaderCalculator', () {
    test('82,5 kg on 20 kg bar loads 25 + 5 + 1,25 kg per side', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 82.5);
      expect(result.platesPerSide, [25.0, 5.0, 1.25]);
      expect(result.loadedWeightKg, 82.5);
      expect(result.isExact, isTrue);
      expect(result.formatPerSideFr(), '25 + 5 + 1,25 kg');
    });

    test('87,5 kg on 20 kg bar loads 25 + 5 + 2,5 + 1,25 kg per side', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 87.5);
      expect(result.platesPerSide, [25.0, 5.0, 2.5, 1.25]);
      expect(result.loadedWeightKg, 87.5);
      expect(result.isExact, isTrue);
      expect(result.formatPerSideFr(), '25 + 5 + 2,5 + 1,25 kg');
    });

    test('120 kg on 20 kg bar loads two 25 kg plates per side', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 120);
      expect(result.platesPerSide, [25.0, 25.0]);
      expect(result.loadedWeightKg, 120.0);
      expect(result.isExact, isTrue);
      expect(result.formatPerSideFr(), '25 + 25 kg');
    });

    test('15 kg women bar with 55 kg loads one 20 kg plate per side', () {
      final result = PlateLoaderCalculator.calculate(
        targetWeightKg: 55,
        barWeightKg: PlateLoaderCalculator.womenBarWeightKg,
      );
      expect(result.platesPerSide, [20.0]);
      expect(result.loadedWeightKg, 55.0);
      expect(result.isExact, isTrue);
    });

    test('15 kg women bar with 47,5 kg loads 15 + 1,25 kg per side', () {
      final result = PlateLoaderCalculator.calculate(
        targetWeightKg: 47.5,
        barWeightKg: PlateLoaderCalculator.womenBarWeightKg,
      );
      expect(result.platesPerSide, [15.0, 1.25]);
      expect(result.loadedWeightKg, 47.5);
      expect(result.isExact, isTrue);
    });

    test('exact bar weight returns empty plates and Barre seule', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 20);
      expect(result.platesPerSide, isEmpty);
      expect(result.loadedWeightKg, 20.0);
      expect(result.isExact, isTrue);
      expect(result.formatPerSideFr(), 'Barre seule');
    });

    test('target below bar weight returns negative remainder', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 15);
      expect(result.platesPerSide, isEmpty);
      expect(result.loadedWeightKg, 20.0);
      expect(result.remainderKg, -5.0);
      expect(result.isExact, isFalse);
    });

    test('non-multiple of 2,5 kg reports positive remainder', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 83.0);
      expect(result.platesPerSide, [25.0, 5.0, 1.25]);
      expect(result.loadedWeightKg, 82.5);
      expect(result.remainderKg, closeTo(0.5, 0.0001));
      expect(result.isExact, isFalse);
    });

    test('220 kg on 20 kg bar loads four 25 kg plates per side', () {
      final result = PlateLoaderCalculator.calculate(targetWeightKg: 220);
      expect(result.platesPerSide, [25.0, 25.0, 25.0, 25.0]);
      expect(result.loadedWeightKg, 220.0);
      expect(result.isExact, isTrue);
    });

    test('formatWeightFr formats integers and decimals in French', () {
      expect(PlateLoadResult.formatWeightFr(20.0), '20');
      expect(PlateLoadResult.formatWeightFr(2.5), '2,5');
      expect(PlateLoadResult.formatWeightFr(1.25), '1,25');
      expect(PlateLoadResult.formatWeightFr(82.5), '82,5');
    });
  });
}
