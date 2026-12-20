/// Pure Dart Olympic barbell plate calculator tailored for Basic-Fit plates.
///
/// Uses integer grams internally to avoid IEEE-754 floating-point drift on
/// fractional weights such as `1.25 kg` or `2.5 kg`.
class PlateLoadResult {
  const PlateLoadResult({
    required this.targetWeightKg,
    required this.barWeightKg,
    required this.platesPerSide,
    required this.loadedWeightKg,
    required this.remainderKg,
  });

  final double targetWeightKg;
  final double barWeightKg;
  final List<double> platesPerSide;
  final double loadedWeightKg;
  final double remainderKg;

  /// True when the loaded weight matches [targetWeightKg] within 1 gram.
  bool get isExact => remainderKg.abs() < 0.001;

  /// Formats plates for one side in French (e.g. `20 + 10 + 1,25 kg`).
  String formatPerSideFr() {
    if (platesPerSide.isEmpty) return 'Barre seule';
    final joined = platesPerSide.map(formatWeightFr).join(' + ');
    return '$joined kg';
  }

  /// Formats a numeric weight using French comma decimals without trailing `.0`.
  static String formatWeightFr(double kg) {
    final rounded = (kg * 100).round() / 100;
    if ((rounded - rounded.roundToDouble()).abs() < 0.001) {
      return rounded.round().toString();
    }
    var text = rounded.toStringAsFixed(2);
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    return text.replaceAll('.', ',');
  }
}

abstract final class PlateLoaderCalculator {
  static const double defaultBarWeightKg = 20.0;
  static const double womenBarWeightKg = 15.0;
  static const List<double> basicFitPlates = [
    25.0,
    20.0,
    15.0,
    10.0,
    5.0,
    2.5,
    1.25,
  ];

  /// Computes the greedy plate breakdown per side of the barbell.
  static PlateLoadResult calculate({
    required double targetWeightKg,
    double barWeightKg = defaultBarWeightKg,
    List<double> availablePlates = basicFitPlates,
  }) {
    final safeBarKg = barWeightKg < 0 ? 0.0 : barWeightKg;
    final safeTargetKg = targetWeightKg < 0 ? 0.0 : targetWeightKg;

    final barGrams = (safeBarKg * 1000).round();
    final targetGrams = (safeTargetKg * 1000).round();

    if (targetGrams <= barGrams) {
      return PlateLoadResult(
        targetWeightKg: safeTargetKg,
        barWeightKg: safeBarKg,
        platesPerSide: const [],
        loadedWeightKg: safeBarKg,
        remainderKg: (targetGrams - barGrams) / 1000.0,
      );
    }

    final sortedPlatesGrams =
        availablePlates
            .where((p) => p > 0)
            .map((p) => (p * 1000).round())
            .toList()
          ..sort((a, b) => b.compareTo(a));

    var remainingPerSideGrams = (targetGrams - barGrams) ~/ 2;
    final loadedPlates = <double>[];
    var loadedPerSideGrams = 0;

    for (final plateGrams in sortedPlatesGrams) {
      while (remainingPerSideGrams >= plateGrams) {
        loadedPlates.add(plateGrams / 1000.0);
        loadedPerSideGrams += plateGrams;
        remainingPerSideGrams -= plateGrams;
      }
    }

    final loadedTotalGrams = barGrams + (loadedPerSideGrams * 2);
    final remainderGrams = targetGrams - loadedTotalGrams;

    return PlateLoadResult(
      targetWeightKg: safeTargetKg,
      barWeightKg: safeBarKg,
      platesPerSide: List.unmodifiable(loadedPlates),
      loadedWeightKg: loadedTotalGrams / 1000.0,
      remainderKg: remainderGrams / 1000.0,
    );
  }
}
