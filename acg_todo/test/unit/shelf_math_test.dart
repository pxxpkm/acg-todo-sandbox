import 'package:flutter_test/flutter_test.dart';

import 'package:acg_todo/presentation/widgets/bookshelf/shelf_math.dart';

void main() {
  group('shelfBookWidth adaptive', () {
    test('desktop gallery is substantially larger than phone min', () {
      final phone = shelfBookWidth('large', contentWidth: 390);
      final desktop = shelfBookWidth('large', contentWidth: 1400);
      expect(desktop, greaterThan(phone));
      expect(desktop, greaterThanOrEqualTo(200));
      expect(desktop, lessThanOrEqualTo(shelfBookWidthMax('large')));
    });

    test('comfortable desktop larger than phone floor', () {
      final phone = shelfBookWidth('comfortable', contentWidth: 390);
      final desktop = shelfBookWidth('comfortable', contentWidth: 1200);
      expect(desktop, greaterThan(phone));
      expect(desktop, greaterThanOrEqualTo(155));
      expect(desktop, lessThanOrEqualTo(210));
    });
  });

  group('shelfBooksPerRow', () {
    test('comfortable: typical desktop fits multiple; minimum 2', () {
      expect(shelfBooksPerRow(1200, 'comfortable'), greaterThan(3));
      expect(shelfBooksPerRow(120, 'comfortable'), 2);
      expect(shelfBooksPerRow(0, 'comfortable'), 2);
    });

    test('density affects capacity: large fewer, compact more', () {
      final large = shelfBooksPerRow(1200, 'large');
      final comfort = shelfBooksPerRow(1200, 'comfortable');
      final compact = shelfBooksPerRow(1200, 'compact');
      expect(compact, greaterThanOrEqualTo(comfort));
      expect(comfort, greaterThanOrEqualTo(large));
    });
  });

  group('shelfSpinesPerRow', () {
    test('fits many more than face mode; desktop spines are taller/wider', () {
      final spines = shelfSpinesPerRow(1200, 'comfortable');
      final faces = shelfBooksPerRow(1200, 'comfortable');
      expect(spines, greaterThan(faces));
      expect(spines, greaterThanOrEqualTo(4));
      final h = shelfSpineHeight('large', contentWidth: 1400);
      expect(h, greaterThanOrEqualTo(200));
      final w = shelfSpineWidth('large', contentWidth: 1400);
      expect(w, greaterThanOrEqualTo(28));
    });
  });

  group('shelfLeanFor (face)', () {
    test('bounded to ±2.5° and ±4px', () {
      for (final id in ['a', 'b', 'c-123', 'bgm_9982', 'al_555', 'x' * 40]) {
        final lean = shelfLeanFor(id);
        expect(lean.rotationDeg.abs(), lessThanOrEqualTo(2.5));
        expect(lean.dy.abs(), lessThanOrEqualTo(4));
      }
    });

    test('deterministic per id but varies across ids', () {
      expect(
        shelfLeanFor('bgm_1').rotationDeg,
        shelfLeanFor('bgm_1').rotationDeg,
      );
      final set = {
        for (var i = 0; i < 40; i++) shelfLeanFor('item_$i').rotationDeg,
      };
      expect(set.length, greaterThan(3));
    });
  });

  group('shelfSpineLeanFor', () {
    test('bounded to ±4°', () {
      for (final id in ['a', 'bgm_1', 'long' * 5]) {
        expect(shelfSpineLeanFor(id).rotationDeg.abs(), lessThanOrEqualTo(4));
      }
    });
  });

  group('normalizeShelfStyle', () {
    test('defaults to spine', () {
      expect(normalizeShelfStyle(null), 'spine');
      expect(normalizeShelfStyle(''), 'spine');
      expect(normalizeShelfStyle('face'), 'face');
      expect(isShelfSpineStyle('spine'), isTrue);
      expect(isShelfSpineStyle('face'), isFalse);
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

  group('shelfReorderList', () {
    test('move earlier item later', () {
      expect(shelfReorderList([0, 1, 2, 3], 0, 2), [1, 0, 2, 3]);
      expect(shelfReorderList(['a', 'b', 'c'], 0, 3), ['b', 'c', 'a']);
    });

    test('move later item earlier', () {
      expect(shelfReorderList([0, 1, 2, 3], 3, 1), [0, 3, 1, 2]);
    });

    test('noop when same index or OOB from', () {
      expect(shelfReorderList([1, 2], 1, 1), [1, 2]);
      expect(shelfReorderList([1, 2], -1, 0), [1, 2]);
    });
  });
}
