import 'package:acg_todo/presentation/widgets/bookshelf/cat_walk.dart';
import 'package:acg_todo/data/repositories/items_repository.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/item_editor_sheet.dart';
import 'dart:ui' show PointerDeviceKind;
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/library_bookshelf.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/book_spine.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/shelf_flight.dart';
import 'package:acg_todo/presentation/widgets/cover_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Books extends Fake implements ItemsRepository {
  _Books(List<Item> source) : items = [...source];
  final List<Item> items;
  @override
  List<Item> getAll() => [...items];
  @override
  List<String> allTags() => [];
  @override
  Item getById(String id) => items.firstWhere((e) => e.id == id);
  @override
  Future<int> updateProgress(String id, int progress) async {
    final item = getById(id);
    items[items.indexOf(item)] = item.copyWith(currentUnits: progress);
    return progress - item.currentUnits;
  }

  @override
  Future<bool> updateTitle(String id, String title) async {
    items[items.indexWhere((e) => e.id == id)] = getById(
      id,
    ).copyWith(title: title);
    return true;
  }
}

void main() {
  late _Books repo;
  final books = List.generate(
    46,
    (i) => Item(
      id: '$i',
      title: '書名 $i',
      type: 'light_novel',
      posterUrl: 'missing',
      userId: 'local',
    ),
  );
  Future<void> load(
    WidgetTester t, {
    bool quiet = false,
    bool lastOnly = false,
  }) async {
    repo = _Books(books);
    await t.pumpWidget(
      ProviderScope(
        overrides: [itemsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(disableAnimations: quiet),
                child: LibraryBookshelf(
                  items: lastOnly
                      ? [
                          for (final b in books)
                            b == books.last ? b : b.copyWith(posterUrl: null),
                        ]
                      : books,
                  density: 'comfortable',
                  onOpenItem: (_) {},
                  onShelfDetails: (_) {},
                  onReorder: (_, _) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'mouse preview follows pointer then clears on scroll and flight',
    (t) async {
      await load(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      final spines = find.byType(BookSpine);
      await mouse.moveTo(t.getCenter(spines.first));
      await t.pump(const Duration(milliseconds: 50));
      await mouse.moveTo(t.getCenter(spines.at(1)));
      await t.pump(const Duration(milliseconds: 220));
      await t.pumpAndSettle();
      expect(t.widget<ShelfPeek>(find.byType(ShelfPeek)).item, books[1]);
      await t.drag(find.byType(ListView), const Offset(0, -80));
      await t.pumpAndSettle();
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      expect(find.byType(ShelfPeek), findsNothing);
      await mouse.moveTo(t.getCenter(spines.at(2)));
      await t.pump(const Duration(milliseconds: 200));
      await t.pumpAndSettle();
      await mouse.down(t.getCenter(spines.at(2)));
      await mouse.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
      expect(find.byType(ShelfPeek), findsNothing);
      await t.pumpAndSettle();
      expect(find.byType(ItemEditorBody), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.byType(ItemEditorBody), findsNothing);
      await mouse.removePointer();
    },
  );
  testWidgets('narrow shelves, early dismissal and browsing another cover', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await load(t);
    for (final early in [true, false]) {
      await t.tap(find.byType(BookSpine).first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 220));
      if (!early) {
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.zoom_in));
        await t.pumpAndSettle();
        expect(find.byType(CoverGallery), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pumpAndSettle();
        expect(find.textContaining('2 / 46'), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(ItemEditorBody), findsOneWidget);
      }
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ItemEditorBody), findsNothing);
    }
  });
  testWidgets('reduced motion opens the editor immediately', (t) async {
    await load(t, quiet: true);
    await t.tap(find.byType(BookSpine).first);
    await t.pump();
    expect(find.byType(ItemEditorBody), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  });

  testWidgets('draft survives full screen, save updates selected title', (
    t,
  ) async {
    await load(t);
    await t.tap(find.byType(BookSpine).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'New title');
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.zoom_in));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('New title'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(repo.items.first.title, 'New title');
    expect(find.byType(ItemEditorBody), findsNothing);
  });
  testWidgets('cancel asks before dropping edits', (t) async {
    await load(t);
    await t.tap(find.byType(BookSpine).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Draft');
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(repo.items.first.title, books.first.title);
    expect(find.byType(ItemEditorBody), findsNothing);
  });

  testWidgets('progress stays staged until save', (t) async {
    await load(t);
    await t.tap(find.byType(BookSpine).first);
    await t.pumpAndSettle();
    final plus = find.byIcon(Icons.add_circle_outline);
    await t.ensureVisible(plus);
    await t.tap(plus);
    await t.pumpAndSettle();
    expect(repo.items.first.currentUnits, 0);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(repo.items.first.currentUnits, 1);
  });

  testWidgets('tap outside editor dismisses, inside retains the editor', (
    t,
  ) async {
    await load(t);
    await t.tap(find.byType(BookSpine).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Edit item'));
    await t.pumpAndSettle();
    expect(find.byType(ItemEditorBody), findsOneWidget);
    await t.tapAt(const Offset(3, 3));
    await t.pumpAndSettle();
    expect(find.byType(ItemEditorBody), findsNothing);
  });
  testWidgets('background tap protects draft, including on mobile', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await load(t);
    await t.tap(find.byType(BookSpine).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Draft');
    await t.pumpAndSettle();
    await t.tapAt(const Offset(22, 101));
    await t.pumpAndSettle();
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    await t.tapAt(const Offset(20, 112));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(find.byType(ItemEditorBody), findsNothing);
  });
  for (final quiet in [true, false]) {
    testWidgets('cat finds an offscreen book, reduced motion: $quiet', (
      t,
    ) async {
      await load(t, lastOnly: true, quiet: quiet);
      await t.tap(find.byKey(const ValueKey('shelf-cat')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      if (!quiet) expect(find.byType(ItemEditorBody), findsNothing);
      await t.pumpAndSettle();
      expect(
        t.widget<ItemEditorBody>(find.byType(ItemEditorBody)).itemId,
        books.last.id,
      );
      await t.tapAt(const Offset(3, 3));
      await t.pumpAndSettle();
      expect(find.byType(ItemEditorBody), findsNothing);
    });
  }

  for (final viewport in [const Size(390, 844), const Size(1440, 900)]) {
    testWidgets(
      'tabby keeps its size and starting position at ${viewport.width}',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = viewport;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await load(t);
        final cat = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CatWalk,
        );
        final original = t.getRect(cat);
        final originalSize = t.getSize(cat);
        expect(original.width, greaterThan(viewport.width > 1000 ? 154 : 40));
        await t.tap(find.byKey(const ValueKey('shelf-cat')));
        await t.pump();
        expect(t.getSize(cat), originalSize);
        expect((t.getCenter(cat) - original.center).distance, lessThan(.01));
        await t.pump(const Duration(milliseconds: 300));
        expect(t.getSize(cat), originalSize);
        await t.pump(const Duration(milliseconds: 550));
        await t.pump(const Duration(milliseconds: 340));
        expect(t.getSize(cat), originalSize);
        await t.pumpAndSettle();
        expect(find.byType(ItemEditorBody), findsOneWidget);
        await t.tapAt(const Offset(3, 3));
        await t.pumpAndSettle();
      },
    );
  }
}
