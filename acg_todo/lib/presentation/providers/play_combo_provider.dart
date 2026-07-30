import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Session-only +1 combo counter (not persisted).
///
/// Hits within [comboWindow] stack; gaps reset to 1.
class PlayComboNotifier extends Notifier<int> {
  static const comboWindow = Duration(milliseconds: 2500);

  DateTime? _lastHit;

  @override
  int build() => 0;

  /// Register a +1 hit and return the new combo count (≥ 1).
  int registerHit({DateTime? now}) {
    final t = now ?? DateTime.now();
    if (_lastHit != null && t.difference(_lastHit!) <= comboWindow) {
      state = state + 1;
    } else {
      state = 1;
    }
    _lastHit = t;
    return state;
  }

  void reset() {
    state = 0;
    _lastHit = null;
  }
}

final playComboProvider =
    NotifierProvider<PlayComboNotifier, int>(PlayComboNotifier.new);
