import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/presentation/widgets/motion/fade_slide_in.dart';
import 'package:acg_todo/presentation/widgets/motion/progress_hit_fx.dart';
import 'package:acg_todo/presentation/widgets/motion/tilt_card.dart';

void main() {
  group('staggerDelay', () {
    test('first item has no delay; grows per index; hard-capped', () {
      expect(staggerDelay(0), Duration.zero);
      expect(staggerDelay(2), const Duration(milliseconds: 70));
      expect(staggerDelay(100), const Duration(milliseconds: 420));
    });
  });

  group('TiltCard', () {
    Widget host({bool enabled = true}) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              height: 300,
              child: TiltCard(
                enabled: enabled,
                child: const ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('tilts toward pointer and eases back on exit', (tester) async {
      await tester.pumpWidget(host());
      expect(find.byType(TiltCard), findsOneWidget);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(
        location: tester.getCenter(find.byType(TiltCard)),
      );
      // Hover far corner → strong tilt target.
      final topLeft = tester.getTopLeft(find.byType(TiltCard));
      await gesture.moveTo(topLeft + const Offset(8, 8));
      await tester.pump(); // dispatch hover on the next frame
      await tester.pump(const Duration(milliseconds: 250));

      final state = tester.state<TiltCardState>(find.byType(TiltCard));
      expect(state.currentOffset.dx, isNot(0.0));
      expect(state.currentOffset.dy, isNot(0.0));

      // Move pointer fully outside → springs back to flat.
      await gesture.moveTo(const Offset(790, 590));
      await tester.pump(); // dispatch exit frame
      await tester.pumpAndSettle();
      expect(state.currentOffset, Offset.zero);
      await gesture.removePointer();
    });

    testWidgets('disabled TiltCard has no MouseRegion/Transform', (
      tester,
    ) async {
      await tester.pumpWidget(host(enabled: false));
      expect(find.byType(TiltCard), findsOneWidget);
      // Passthrough: no tilt machinery rendered.
      expect(
        find.descendant(
          of: find.byType(TiltCard),
          matching: find.byType(MouseRegion),
        ),
        findsNothing,
      );
    });
  });

  group('FadeSlideIn', () {
    testWidgets('fades to ~1 after its stagger delay', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: FadeSlideIn(index: 0, child: const Text('hi'))),
      );
      expect(find.text('hi'), findsOneWidget);
      await tester.pump();
      await tester.pumpAndSettle();
      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: find.byType(FadeSlideIn),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fade.opacity.value, 1.0);
    });
  });

  group('ProgressHitFxOverlay', () {
    testWidgets('renders +1 and combo then completes', (tester) async {
      var done = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProgressHitFxOverlay(
              label: '+1',
              sublabel: '3/12 話',
              color: AppColors.anime,
              combo: 3,
              onDone: () => done = true,
            ),
          ),
        ),
      );
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('COMBO ×3'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(done, isTrue);
    });
  });
}
