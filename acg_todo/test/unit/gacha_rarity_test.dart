import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:acg_todo/domain/services/gacha_rarity.dart';

void main() {
  group('rollGachaRarity', () {
    test('covers all tiers over many rolls', () {
      final rng = Random(7);
      final seen = <GachaRarity>{};
      for (var i = 0; i < 500; i++) {
        seen.add(rollGachaRarity(rng));
      }
      expect(seen, containsAll(GachaRarity.values));
    });

    test('deterministic with fixed Random seed', () {
      final a = rollGachaRarity(Random(99));
      final b = rollGachaRarity(Random(99));
      expect(a, b);
    });

    test('rough weight: N most common, SSR rarest', () {
      final rng = Random(12345);
      final counts = {for (final r in GachaRarity.values) r: 0};
      const n = 10000;
      for (var i = 0; i < n; i++) {
        final r = rollGachaRarity(rng);
        counts[r] = counts[r]! + 1;
      }
      expect(counts[GachaRarity.n]!, greaterThan(counts[GachaRarity.r]!));
      expect(counts[GachaRarity.r]!, greaterThan(counts[GachaRarity.sr]!));
      expect(counts[GachaRarity.sr]!, greaterThan(counts[GachaRarity.ssr]!));
      // N around 70%
      expect(counts[GachaRarity.n]! / n, closeTo(0.70, 0.05));
      // SSR around 1%
      expect(counts[GachaRarity.ssr]! / n, closeTo(0.01, 0.015));
    });
  });

  group('GachaRarity labels', () {
    test('labels and weights ordered', () {
      expect(GachaRarity.n.label, 'N');
      expect(GachaRarity.ssr.label, 'SSR');
      expect(GachaRarity.ssr.weight, greaterThan(GachaRarity.n.weight));
    });
  });
}
