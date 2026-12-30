import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/services/round_generators.dart';

void main() {
  test('generateFaceProfiles returns unique names and jobs per round', () {
    final rng = Random(42);
    final profiles = RoundGenerators.generateFaceProfiles(count: 5, random: rng);

    expect(profiles.length, 5);
    expect(profiles.map((p) => p.name).toSet().length, 5);
    expect(profiles.map((p) => p.job).toSet().length, 5);
  });

  test('generateChessPositions keeps unique squares within bounds', () {
    final rng = Random(123);
    for (final size in [4, 6, 8]) {
      final pos = RoundGenerators.generateChessPositions(gridSize: size, random: rng);
      expect(pos.length, 4);
      for (final key in pos.keys) {
        expect(key, greaterThanOrEqualTo(0));
        expect(key, lessThan(size * size));
      }
    }
  });

  test('extendCorsiSequence preserves history and stays in bounds', () {
    final rng = Random(7);
    var seq = <int>[];
    for (var round = 1; round <= 6; round++) {
      final prev = List<int>.from(seq);
      seq = RoundGenerators.extendCorsiSequence(
        currentSequence: seq,
        gridSize: 3,
        random: rng,
      );
      expect(seq.length, round);
      expect(seq.sublist(0, prev.length), prev);
      expect(seq.last, inInclusiveRange(0, 8));
    }
  });
}
