import 'package:flutter/material.dart';

/// 開書抵達 hint: a brief dark 「書脊」 strip on the cover's left edge that
/// fades away right after the detail page arrives (runs once per mount).
class ArrivingSpine extends StatefulWidget {
  const ArrivingSpine({super.key});

  @override
  State<ArrivingSpine> createState() => _ArrivingSpineState();
}

class _ArrivingSpineState extends State<ArrivingSpine> {
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _gone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) return const SizedBox.shrink();
    return AnimatedOpacity(
      opacity: _gone ? 0 : 1,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
      child: Container(
        width: 5,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: 0.55),
              Colors.black.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
