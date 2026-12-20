import 'package:acg_todo/presentation/widgets/poster_image_widget.dart';
import 'package:acg_todo/data/local/goal_settings_store.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/cover_gallery.dart';
import 'package:acg_todo/presentation/widgets/poster_gacha_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Settings extends Fake implements GoalSettingsStore {
  @override
  bool get titleSimpToTrad => false;
}

void main() {
  final books = List.generate(
    4,
    (i) => Item(
      id: '$i',
      title: 'Book $i',
      type: 'manga',
      userId: 'u',
      posterUrl: i == 3 ? null : 'missing',
    ),
  );
  Future<void> start(
    WidgetTester t,
    List<Item> items, {
    bool quiet = false,
  }) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [goalSettingsStoreProvider.overrideWithValue(_Settings())],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: quiet),
            child: PosterGachaDialog(items: items, onOpenItem: (_) {}),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('reveal each illustrated book once and view full cover', (
    t,
  ) async {
    await start(t, books);
    final seen = <String>{};
    for (int i = 0; i < 3; i++) {
      await t.tapAt(const Offset(400, 300));
      await t.pumpAndSettle();
      final name = find.textContaining('Book ');
      seen.add(t.widget<Text>(name).data!);
      await t.tapAt(const Offset(400, 180));
      await t.pumpAndSettle();
      expect(find.byType(CoverGallery), findsOneWidget);
      Navigator.of(t.element(find.byType(CoverGallery))).pop();
      await t.pumpAndSettle();
      await t.tap(find.text('Roll again'));
      await t.pumpAndSettle();
    }
    expect(seen, {'Book 0', 'Book 1', 'Book 2'});
  });
  testWidgets('quick draw without motion and with a single book', (t) async {
    await start(t, [books.first], quiet: true);
    await t.tap(find.text('Surprise me'));
    await t.pump();
    expect(find.text('Book 0'), findsOneWidget);
  });
  testWidgets('the image stays mounted from the card back to reveal', (
    t,
  ) async {
    await start(t, books);
    await t.tapAt(const Offset(400, 300));
    await t.pump();
    final face = find.byType(PosterImageWidget, skipOffstage: false);
    final poster = t.widget<PosterImageWidget>(face);
    await t.pump(const Duration(milliseconds: 850));
    expect(t.widget<PosterImageWidget>(face), same(poster));
    await t.pumpAndSettle();
    expect(t.widget<PosterImageWidget>(face), same(poster));
  });
  testWidgets('empty library has no draw action', (t) async {
    await start(t, []);
    expect(find.text('Surprise me'), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });
}
