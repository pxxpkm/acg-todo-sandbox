import 'package:flutter_test/flutter_test.dart';

import 'package:acg_todo/presentation/widgets/bookshelf/shelf_math.dart';

void main() {
  group('shelfBooksPerRow', () {
    test('comfortable: typical desktop fits multiple; minimum 2', () {
      expect(shelfBooksPerRow(1200, 'comfortable'), greaterThan(5));
      expect(shelfBooksPerRow(120, 'comfortable'), 2);
      expect(shelfBooksPerRow(0, 'comfortable'), 2);
    });

    test('density affects capacity: large fewer, compact more', () {
      final large = shelfBooksPerRow(1000, 'large');
      final comfort = shelfBooksPerRow(1000, 'comfortable');
      final compact = shelfBooksPerRow(1000, 'compact');
      expect(compact, greaterThan(comfort));
      expect(comfort, greaterThan(large));
    });
  });

  group('shelfLeanFor', () {
    test('bounded to ±0.8° and ±2px', () {
      for (final id in ['a', 'b', 'c-123', 'bgm_9982', 'al_555', 'x' * 40]) {
        final lean = shelfLeanFor(id);
        expect(lean.rotationDeg.abs(), lessThanOrEqualTo(0.8));
        expect(lean.dy.abs(), lessThanOrEqualTo(2));
      }
    });

    test('deterministic per id but varies across ids', () {
      expect(shelfLeanFor('bgm_1').rotationDeg, shelfLeanFor('bgm_1').rotationDeg);
      final set = {
        for (var i = 0; i < 40; i++) shelfLeanFor('item_$i').rotationDeg,
      };
      expect(set.length, greaterThan(3)); // not every book identical
    });
  });

  group('shelfChunk', () {
    test('splits into rows, last row partial', () {
      final rows = shelfChunk([1, 2, 3, 4, 5], 2);
      expect(rows, [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect(shelfChunk(<int>[], 3), isEmpty);
    });
  });

  group('shelfLeanAtHover', () {
    test('t=0 equals rest; t=1 lifts and straightens', () {
      const rest = ShelfLean(rotationDeg: 0.8, dy: 2);
      final idle = shelfLeanAtHover(rest, 0);
      expect(idle.rotationDeg, rest.rotationDeg);
      expect(idle.dy, rest.dy);

      final full = shelfLeanAtHover(rest, 1);
      expect(
        full.rotationDeg,
        closeTo(0.8 * shelfHoverStraighten, 1e-9),
      );
      expect(full.dy, closeTo(2 - shelfHoverLift, 1e-9));
      expect(shelfHoverLift, greaterThanOrEqualTo(18));
    });
  });
}
