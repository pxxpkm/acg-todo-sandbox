import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';

/// Overlay juice for +1: stamp + floating damage number + optional combo.
///
/// Honours [MediaQuery.disableAnimations] (caller should skip insert).
class ProgressHitFxOverlay extends StatefulWidget {
  final String label;
  final String? sublabel;
  final Color color;
  final int combo;
  final VoidCallback onDone;

  const ProgressHitFxOverlay({
    super.key,
    required this.label,
    this.sublabel,
    required this.color,
    this.combo = 1,
    required this.onDone,
  });

  @override
  State<ProgressHitFxOverlay> createState() => _ProgressHitFxOverlayState();
}

class _ProgressHitFxOverlayState extends State<ProgressHitFxOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _stampScale;
  late final Animation<double> _stampOpacity;
  late final Animation<double> _floatY;
  late final Animation<double> _floatOpacity;
  late final Animation<double> _comboOpacity;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringOpacity;
  late final Animation<double> _scrimOpacity;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

    _scrimOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.28), weight: 12),
      TweenSequenceItem(tween: ConstantTween(0.22), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.22, end: 0.0), weight: 48),
    ]).animate(curved);

    _stampScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.8, end: 0.92)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 35,
      ),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.05), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1.05), weight: 50),
    ]).animate(curved);

    _stampOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 12),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 38),
    ]).animate(curved);

    _floatY = Tween<double>(begin: 12, end: -72).animate(curved);
    _floatOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(curved);

    _comboOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(curved);

    _ringScale = Tween<double>(begin: 0.35, end: 2.1).animate(
      CurvedAnimation(
        parent: _c,
        curve: const Interval(0, 0.55, curve: Curves.easeOut),
      ),
    );
    _ringOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 0.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.4, end: 0.0), weight: 60),
    ]).animate(curved);

    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showCombo = widget.combo >= 2;
    final showRing = widget.combo >= 3;

    return IgnorePointer(
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return Stack(
              fit: StackFit.expand,
              children: [
                // Dim flash — hard to miss even on busy posters.
                ColoredBox(
                  color: Colors.black.withValues(
                    alpha: _scrimOpacity.value.clamp(0.0, 1.0),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: Offset(0, _floatY.value),
                        child: Opacity(
                          opacity: _floatOpacity.value.clamp(0.0, 1.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.label,
                                style: TextStyle(
                                  fontSize: 56,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  height: 1,
                                  color: widget.color,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.55),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                    Shadow(
                                      color: widget.color.withValues(alpha: 0.6),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.sublabel != null) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.paperElevated
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    widget.sublabel!,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.inkPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Opacity(
                        opacity: _stampOpacity.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: _stampScale.value,
                          child: _StampBadge(color: widget.color),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showRing)
                  Center(
                    child: Opacity(
                      opacity: _ringOpacity.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: _ringScale.value,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accent,
                              width: 4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (showCombo)
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 80,
                    left: 0,
                    right: 0,
                    child: Opacity(
                      opacity: _comboOpacity.value.clamp(0.0, 1.0),
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withValues(alpha: 0.5),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            child: Text(
                              'COMBO ×${widget.combo}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StampBadge extends StatelessWidget {
  final Color color;

  const _StampBadge({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.22),
        border: Border.all(color: color, width: 4),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 18),
        ],
      ),
      child: Icon(Icons.check_rounded, color: color, size: 40),
    );
  }
}

/// Insert a one-shot +1 juice overlay.
///
/// Returns `true` if the overlay was inserted. Uses the **root** overlay so
/// nested shells / go_router routes still work.
bool showProgressHitFx(
  BuildContext context, {
  required String label,
  String? sublabel,
  required Color color,
  int combo = 1,
}) {
  final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  if (reduce) return false;

  // rootOverlay: true — shell nested Scaffolds often lack a local Overlay.
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return false;

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => ProgressHitFxOverlay(
      label: label,
      sublabel: sublabel,
      color: color,
      combo: combo,
      onDone: () {
        entry.remove();
      },
    ),
  );
  overlay.insert(entry);
  return true;
}
