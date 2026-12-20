import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/widgets/cover_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'gallery turns by swipe and keyboard and opens selected details',
    (tester) async {
      final items = List.generate(
        3,
        (i) => Item(
          id: '$i',
          title: 'Book $i',
          type: 'manga',
          userId: 'u',
          posterUrl: 'missing',
        ),
      );
      Item? result;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => openCoverGallery(
                  context,
                  items,
                  items.first,
                  (i) => result = i,
                ),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 / 3'), findsOneWidget);
      await tester.dragFrom(const Offset(450, 300), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 / 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.textContaining('3 / 3'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.zoom_in));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byIcon(Icons.zoom_out));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();
      expect(result, items.last);
    },
  );
}
