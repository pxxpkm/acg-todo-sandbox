import 'dart:math' as math;

/// Pure layout math for the wooden bookshelf view (unit-testable).

/// How a single book leans on the shelf (stable per item id).
class ShelfLean {
  /// Rotation around the book's bottom-center, degrees (±0.8).
  final double rotationDeg;

  /// Vertical offset in px (±2) — books sit at slightly varied heights.
  final double dy;

  const ShelfLean({required this.rotationDeg, required this.dy});

  double get rotationRad => rotationDeg * math.pi / 180;
}

/// Deterministic organic leaning from the item id (±0.8°, ±2px).
ShelfLean shelfLeanFor(String itemId) {
  final h = itemId.hashCode;
  final rotationSteps = (h % 17) - 8; // -8..8 → ±0.8° in 0.1 steps
  final dySteps = ((h >> 5) % 5) - 2; // -2..2 px
  return ShelfLean(
    rotationDeg: rotationSteps / 10.0,
    dy: dySteps.toDouble(),
  );
}

/// Book slot widths (poster 2:3) per library density key
/// (`home_grid_density`: large | comfortable | compact).
double shelfBookWidth(String density, {double fallback = 128}) {
  switch (density) {
    case 'large':
      return 148;
    case 'compact':
      return 108;
    case 'comfortable':
    default:
      return fallback;
  }
}

/// Books per shelf row for [contentWidth] (always ≥ 2).
int shelfBooksPerRow(
  double contentWidth,
  String density, {
  double gutter = 12,
  double sidePadding = 16,
}) {
  final bookW = shelfBookWidth(density);
  final usable = contentWidth - sidePadding * 2;
  final count = ((usable + gutter) / (bookW + gutter)).floor();
  return count < 2 ? 2 : count;
}

/// Split [ids] into shelf rows of [perRow] (last row may be short).
List<List<T>> shelfChunk<T>(List<T> ids, int perRow) {
  if (perRow < 1) return [ids];
  final rows = <List<T>>[];
  for (var i = 0; i < ids.length; i += perRow) {
    final end = math.min(i + perRow, ids.length);
    rows.add(ids.sublist(i, end));
  }
  return rows;
}

// ── Hover «pull book off shelf» ──────────────────────────────────

/// Vertical lift (px) when the pointer hovers a leaning book.
/// Kept bold so desktop hover is obvious (was 10 — too subtle).
const double shelfHoverLift = 22;

/// How much of the lean angle remains on hover (0 = fully upright).
const double shelfHoverStraighten = 0.12;

/// Hover animation duration.
const Duration shelfHoverDuration = Duration(milliseconds: 180);

/// Interpolate lean for hover: [t] 0 = rest, 1 = full hover.
ShelfLean shelfLeanAtHover(ShelfLean rest, double t) {
  final clamped = t.clamp(0.0, 1.0);
  final rot =
      rest.rotationDeg * (1 - clamped * (1 - shelfHoverStraighten));
  final dy = rest.dy - shelfHoverLift * clamped;
  return ShelfLean(rotationDeg: rot, dy: dy);
}
