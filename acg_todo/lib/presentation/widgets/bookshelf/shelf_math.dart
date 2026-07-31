import 'dart:math' as math;

/// Pure layout math for the wooden bookshelf view (unit-testable).

/// Face-forward book lean on the shelf (stable per item id).
class ShelfLean {
  /// Rotation around the book's bottom-center, degrees.
  final double rotationDeg;

  /// Vertical offset in px — books sit at slightly varied heights.
  final double dy;

  const ShelfLean({required this.rotationDeg, required this.dy});

  double get rotationRad => rotationDeg * math.pi / 180;
}

/// Face mode: visible lean (±2.5°) + height jitter (±4px).
ShelfLean shelfLeanFor(String itemId) {
  final h = itemId.hashCode;
  final rotationSteps = (h % 21) - 10; // -10..10 → ±2.5° in 0.25 steps
  final dySteps = ((h >> 5) % 9) - 4; // -4..4 px
  return ShelfLean(
    rotationDeg: rotationSteps / 4.0,
    dy: dySteps.toDouble(),
  );
}

/// Spine mode: stronger lean (±4°) so upright rows feel organic.
ShelfLean shelfSpineLeanFor(String itemId) {
  final h = itemId.hashCode;
  final rotationSteps = (h % 17) - 8; // -8..8 → ±4° in 0.5 steps
  final dySteps = ((h >> 4) % 7) - 3; // -3..3 px
  return ShelfLean(
    rotationDeg: rotationSteps / 2.0,
    dy: dySteps.toDouble(),
  );
}

// ── Shared chrome ────────────────────────────────────────────────

double _sidePad(double contentWidth) => contentWidth >= 1100 ? 28 : 20;

double _faceGutter(String density) {
  switch (density) {
    case 'large':
      return 20;
    case 'compact':
      return 12;
    case 'comfortable':
    default:
      return 16;
  }
}

/// Target face columns for a given viewport (desktop → fewer, larger books).
int shelfFaceTargetColumns(double contentWidth, String density) {
  if (contentWidth <= 0) return 2;
  // Prefer “poster gallery” density on wide screens.
  final ideal = switch (density) {
    'large' => contentWidth / 240, // ~220–240px cover on desktop
    'compact' => contentWidth / 150,
    'comfortable' || _ => contentWidth / 190,
  };
  final n = ideal.floor();
  final minC = switch (density) {
    'large' => 3,
    'compact' => 4,
    _ => 3,
  };
  final maxC = switch (density) {
    'large' => 7,
    'compact' => 12,
    _ => 9,
  };
  return n.clamp(minC, maxC);
}

// ── Face (cover-forward) sizes ───────────────────────────────────

/// Minimum cover width by density (phones / narrow).
double shelfBookWidthMin(String density) {
  switch (density) {
    case 'large':
      return 168;
    case 'compact':
      return 120;
    case 'comfortable':
    default:
      return 148;
  }
}

/// Maximum cover width (ultrawide cap so books don’t become billboards).
double shelfBookWidthMax(String density) {
  switch (density) {
    case 'large':
      return 260;
    case 'compact':
      return 170;
    case 'comfortable':
    default:
      return 210;
  }
}

/// Right-edge “book brick” thickness for face mode.
double shelfFaceThickness(String density) {
  switch (density) {
    case 'large':
      return 18;
    case 'compact':
      return 11;
    case 'comfortable':
    default:
      return 14;
  }
}

/// Cover width for [contentWidth] + density (grows on desktop).
///
/// Legacy no-arg call sites: pass [contentWidth] 0 → returns min width.
double shelfBookWidth(
  String density, {
  double contentWidth = 0,
  double fallback = 148,
}) {
  if (contentWidth <= 0) {
    return shelfBookWidthMin(density);
  }
  final cols = shelfFaceTargetColumns(contentWidth, density);
  final gutter = _faceGutter(density);
  final pad = _sidePad(contentWidth) * 2 + 24; // rails ~12 each
  final thick = shelfFaceThickness(density);
  final usable = contentWidth - pad;
  final slot = (usable - gutter * (cols - 1)) / cols;
  final cover = slot - thick;
  return cover.clamp(shelfBookWidthMin(density), shelfBookWidthMax(density));
}

/// Books per face-mode row for [contentWidth].
int shelfBooksPerRow(
  double contentWidth,
  String density, {
  double gutter = 16,
  double sidePadding = 20,
}) {
  final g = _faceGutter(density);
  final bookW = shelfBookWidth(density, contentWidth: contentWidth) +
      shelfFaceThickness(density);
  final pad = _sidePad(contentWidth);
  final usable = contentWidth - pad * 2 - 24;
  final count = ((usable + g) / (bookW + g)).floor();
  return count < 2 ? 2 : count;
}

// ── Spine (upright) sizes ────────────────────────────────────────

double shelfSpineWidthMin(String density) {
  switch (density) {
    case 'large':
      return 30;
    case 'compact':
      return 18;
    case 'comfortable':
    default:
      return 24;
  }
}

double shelfSpineWidthMax(String density) {
  switch (density) {
    case 'large':
      return 44;
    case 'compact':
      return 28;
    case 'comfortable':
    default:
      return 36;
  }
}

/// Spine width scales with viewport (desktop upright books are readable).
double shelfSpineWidth(String density, {double contentWidth = 0}) {
  if (contentWidth <= 0) return shelfSpineWidthMin(density);
  // Aim ~14–22 spines on a 1200px shelf depending on density.
  final target = switch (density) {
    'large' => contentWidth / 48,
    'compact' => contentWidth / 32,
    _ => contentWidth / 40,
  };
  final cols = target.floor().clamp(8, 28);
  final g = 4.0;
  final pad = _sidePad(contentWidth) * 2 + 24;
  final usable = contentWidth - pad;
  final w = (usable - g * (cols - 1)) / cols;
  return w.clamp(shelfSpineWidthMin(density), shelfSpineWidthMax(density));
}

/// Spine height ~ 6.5–7× width (standing novel proportions).
double shelfSpineHeight(String density, {double contentWidth = 0}) {
  final w = shelfSpineWidth(density, contentWidth: contentWidth);
  final h = w * 6.8;
  final minH = switch (density) {
    'large' => 200.0,
    'compact' => 150.0,
    _ => 175.0,
  };
  final maxH = switch (density) {
    'large' => 300.0,
    'compact' => 210.0,
    _ => 250.0,
  };
  return h.clamp(minH, maxH);
}

/// Spines per row for [contentWidth].
int shelfSpinesPerRow(
  double contentWidth,
  String density, {
  double gutter = 4,
  double sidePadding = 20,
}) {
  final spineW = shelfSpineWidth(density, contentWidth: contentWidth);
  final pad = _sidePad(contentWidth);
  final usable = contentWidth - pad * 2 - 24;
  final count = ((usable + gutter) / (spineW + gutter)).floor();
  return count < 4 ? 4 : (count > 36 ? 36 : count);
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

/// Vertical lift (px) when the pointer hovers a book.
const double shelfHoverLift = 22;

/// Spine hover: pull “out” (negative Y) a bit more.
const double shelfSpineHoverLift = 16;

/// How much of the lean angle remains on hover (0 = fully upright).
const double shelfHoverStraighten = 0.12;

/// Hover animation duration.
const Duration shelfHoverDuration = Duration(milliseconds: 180);

/// Interpolate lean for hover: [t] 0 = rest, 1 = full hover.
ShelfLean shelfLeanAtHover(
  ShelfLean rest,
  double t, {
  double lift = shelfHoverLift,
}) {
  final clamped = t.clamp(0.0, 1.0);
  final rot =
      rest.rotationDeg * (1 - clamped * (1 - shelfHoverStraighten));
  final dy = rest.dy - lift * clamped;
  return ShelfLean(rotationDeg: rot, dy: dy);
}

/// Reorder a flat id list after drag from [from] onto slot [to]
/// (insert-before semantics after remove, matching Flutter reorderable).
List<T> shelfReorderList<T>(List<T> source, int from, int to) {
  if (from == to) return List<T>.from(source);
  if (from < 0 || from >= source.length) return List<T>.from(source);
  final list = List<T>.from(source);
  final item = list.removeAt(from);
  var insertAt = to;
  if (insertAt > from) insertAt -= 1;
  insertAt = insertAt.clamp(0, list.length);
  list.insert(insertAt, item);
  return list;
}

/// Normalize stored shelf style. Default **spine** (true bookshelf).
String normalizeShelfStyle(String? raw) {
  if (raw == 'face') return 'face';
  return 'spine';
}

bool isShelfSpineStyle(String? raw) => normalizeShelfStyle(raw) == 'spine';
