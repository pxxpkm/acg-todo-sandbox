import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'poster_image_widget.dart';

/// The gallery owns only a temporary viewing position, never library progress.
Future<void> openCoverGallery(
  BuildContext context,
  List<Item> items,
  Item initial,
  ValueChanged<Item> details,
) async {
  final list = List<Item>.unmodifiable(items);
  final start = list.indexWhere((e) => e.id == initial.id);
  if (start < 0 || (initial.posterUrl ?? '').isEmpty) {
    details(initial);
    return;
  }
  final selected = await showGeneralDialog<Item>(
    context: context,
    barrierColor: Colors.black,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 430),
    pageBuilder: (_, _, _) => CoverGallery(items: list, start: start),
    transitionBuilder: (_, animation, _, child) {
      final t = Curves.easeInOutCubic.transform(animation.value);
      return Opacity(
        opacity: t,
        child: Transform(
          alignment: Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0006)
            ..rotateY(-.36 * math.sin(math.pi * t))
            ..scaleByDouble(.72 + .28 * t, .72 + .28 * t, 1, 1),
          child: child,
        ),
      );
    },
  );
  if (selected != null && context.mounted) details(selected);
}

class CoverGallery extends StatefulWidget {
  final List<Item> items;
  final int start;
  final ValueChanged<int>? onChanged;
  const CoverGallery({
    super.key,
    this.onChanged,
    required this.items,
    required this.start,
  });
  @override
  State<CoverGallery> createState() => _CoverGalleryState();
}

class _CoverGalleryState extends State<CoverGallery>
    with SingleTickerProviderStateMixin {
  late int index = widget.start;
  late final turn = AnimationController(vsync: this);
  int direction = 1;
  bool controls = true;
  bool zoom = false;
  Timer? hide;
  final zoomController = TransformationController();
  int get other => (index + direction) % widget.items.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reveal();
  }

  void reveal() {
    hide?.cancel();
    if (!controls) setState(() => controls = true);
    if (!MediaQuery.accessibleNavigationOf(context)) {
      hide = Timer(
        const Duration(seconds: 3),
        () => setState(() => controls = false),
      );
    }
  }

  @override
  void dispose() {
    hide?.cancel();
    zoomController.dispose();
    turn.dispose();
    super.dispose();
  }

  Future<void> settle(int d, {bool commit = true}) async {
    if (turn.isAnimating || zoom || widget.items.length < 2) return;
    setState(() => direction = d);
    final target = commit ? 1.0 : 0.0;
    try {
      if (!MediaQuery.disableAnimationsOf(context)) {
        await turn
            .animateTo(
              target,
              curve: Curves.easeInOutCubic,
              duration: Duration(
                milliseconds: (520 * (target - turn.value).abs()).round(),
              ),
            )
            .orCancel;
      }
      if (!mounted) return;
      setState(() {
        if (commit) {
          index = other;
          widget.onChanged?.call(index);
        }
        turn.value = 0;
      });
      reveal();
    } on TickerCanceled {
      /* Closed during a turn. */
    }
  }

  Widget image(int i) {
    final item = widget.items[i];
    return Semantics(
      label: item.title,
      child: PosterImageWidget(
        key: ValueKey(item.id),
        posterUrl: item.posterUrl,
        type: item.type,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget page(double width) {
    if (zoom) {
      return InteractiveViewer(
        minScale: 1,
        maxScale: 4,
        transformationController: zoomController,
        child: image(index),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (event) {
        if (turn.isAnimating || widget.items.length < 2) return;
        final delta = turn.value * direction - event.delta.dx / width;
        if (direction != delta.sign.toInt() && delta != 0) {
          setState(() => direction = delta.sign.toInt());
        }
        turn.value = delta.abs().clamp(0, 1);
      },
      onHorizontalDragCancel: () => settle(direction, commit: false),
      onHorizontalDragEnd: (e) {
        final v = -(e.primaryVelocity ?? 0);
        settle(
          v.abs() > 400 ? v.sign.toInt() : direction,
          commit: v.abs() > 400 || turn.value > .21,
        );
      },
      child: AnimatedBuilder(
        animation: turn,
        child: image(index),
        builder: (_, child) {
          final t = turn.value;
          if (t == 0 || MediaQuery.disableAnimationsOf(context)) return child!;
          final spine = direction == 1
              ? Alignment.centerLeft
              : Alignment.centerRight;
          return Stack(
            fit: StackFit.expand,
            children: [
              image(other),
              ColoredBox(color: Colors.black.withValues(alpha: .55 * (1 - t))),
              Transform(
                alignment: spine,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .34 / width)
                  ..rotateY(-direction * t * math.pi),
                child: t < .5
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          child!,
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: spine,
                                end: -spine,
                                colors: [
                                  Colors.black.withValues(alpha: t * .75),
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: t * .32),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Opacity(
                        opacity: 2 * (1 - t),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white38,
                                Colors.white,
                                Colors.white70,
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final w = math.min(size.width, size.height * .78);
    void close() => Navigator.pop(context);
    void magnify() {
      zoomController.value = Matrix4.identity()
        ..translateByDouble(-size.width / 2, -size.height / 2, 0, 1)
        ..scaleByDouble(2, 2, 1, 1);
      setState(() => zoom = !zoom);
      reveal();
    }

    return Material(
      color: Colors.black,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): close,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => settle(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => settle(1),
        },
        child: Focus(
          autofocus: true,
          child: MouseRegion(
            onHover: (_) => reveal(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (controls) {
                        hide?.cancel();
                        setState(() => controls = false);
                      } else {
                        reveal();
                      }
                    },
                    onDoubleTap: magnify,
                    child: SizedBox(
                      width: zoom ? size.width : w,
                      height: size.height,
                      child: page(w),
                    ),
                  ),
                ),
                IgnorePointer(
                  ignoring: !controls,
                  child: AnimatedOpacity(
                    opacity: controls ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: IconButtonTheme(
                          data: IconButtonThemeData(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Align(
                                alignment: Alignment.topLeft,
                                child: IconButton(
                                  tooltip: l.close,
                                  onPressed: close,
                                  icon: const Icon(Icons.close),
                                ),
                              ),
                              Align(
                                alignment: Alignment.topRight,
                                child: IconButton(
                                  onPressed: magnify,
                                  icon: Icon(
                                    zoom ? Icons.zoom_out : Icons.zoom_in,
                                  ),
                                ),
                              ),
                              if (!zoom && widget.items.length > 1)
                                for (final d in [-1, 1])
                                  Align(
                                    alignment: Alignment(
                                      d.toDouble(),
                                      size.width < 700 ? .85 : 0,
                                    ),
                                    child: IconButton(
                                      onPressed: () => settle(d),
                                      icon: Icon(
                                        d < 0
                                            ? Icons.chevron_left
                                            : Icons.chevron_right,
                                      ),
                                    ),
                                  ),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.black87,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(
                                    context,
                                    widget.items[index],
                                  ),
                                  icon: const Icon(Icons.info_outline),
                                  label: Text(
                                    '${index + 1} / ${widget.items.length}    ·    ${l.details}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
