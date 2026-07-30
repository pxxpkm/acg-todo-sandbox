import 'dart:math';

/// Pure-fun gacha rarity tiers (does not affect pins / progress).
enum GachaRarity {
  n,
  r,
  sr,
  ssr;

  String get label => switch (this) {
        GachaRarity.n => 'N',
        GachaRarity.r => 'R',
        GachaRarity.sr => 'SR',
        GachaRarity.ssr => 'SSR',
      };

  String get flavor => switch (this) {
        GachaRarity.n => '普通',
        GachaRarity.r => '稀有',
        GachaRarity.sr => '超稀有',
        GachaRarity.ssr => '傳說',
      };

  /// Relative visual weight (border / confetti intensity).
  int get weight => switch (this) {
        GachaRarity.n => 1,
        GachaRarity.r => 2,
        GachaRarity.sr => 3,
        GachaRarity.ssr => 4,
      };
}

/// Cumulative weights: N 70% · R 22% · SR 7% · SSR 1%.
const gachaRarityCumulative = <(GachaRarity, double)>[
  (GachaRarity.n, 0.70),
  (GachaRarity.r, 0.92),
  (GachaRarity.sr, 0.99),
  (GachaRarity.ssr, 1.0),
];

/// Roll a rarity. Pass [random] (or seed via [Random]) for tests.
GachaRarity rollGachaRarity([Random? random]) {
  final rng = random ?? Random();
  final roll = rng.nextDouble();
  for (final (rarity, ceiling) in gachaRarityCumulative) {
    if (roll < ceiling) return rarity;
  }
  return GachaRarity.ssr;
}

/// Resolve a rarity color for UI (caller may prefer theme accents).
/// Kept pure so tests don't need Flutter binding for roll logic.
int gachaRarityArgb(GachaRarity r) => switch (r) {
      GachaRarity.n => 0xFF9E9E9E,
      GachaRarity.r => 0xFF42A5F5,
      GachaRarity.sr => 0xFFAB47BC,
      GachaRarity.ssr => 0xFFFFB300,
    };
