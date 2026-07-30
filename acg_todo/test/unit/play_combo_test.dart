import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acg_todo/presentation/providers/play_combo_provider.dart';

void main() {
  test('combo stacks within window and resets after gap', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(playComboProvider.notifier);
    final t0 = DateTime(2026, 7, 29, 12, 0, 0);

    expect(n.registerHit(now: t0), 1);
    expect(
      n.registerHit(now: t0.add(const Duration(milliseconds: 500))),
      2,
    );
    expect(
      n.registerHit(now: t0.add(const Duration(milliseconds: 1000))),
      3,
    );
    // Gap > 2.5s → reset
    expect(
      n.registerHit(now: t0.add(const Duration(seconds: 5))),
      1,
    );
  });

  test('reset clears state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(playComboProvider.notifier);
    n.registerHit(now: DateTime(2026, 1, 1));
    n.registerHit(now: DateTime(2026, 1, 1, 0, 0, 1));
    n.reset();
    expect(container.read(playComboProvider), 0);
    expect(n.registerHit(now: DateTime(2026, 1, 1, 0, 0, 2)), 1);
  });
}
