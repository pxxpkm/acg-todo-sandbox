import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../domain/entities/item.dart';
import '../../../core/theme/poster_ink.dart';
import '../cover_gallery.dart';
import '../item_editor_sheet.dart';
import '../../../core/theme/app_colors.dart';
import '../poster_image_widget.dart';
import 'book_spine.dart';

/// The same closed volume travels between its shelf slot and the editor.
/// One persistent cover avoids a second decode when it lands.
Future<Item?> takeFromShelf(
  BuildContext context,
  List<Item> items,
  int index,
  Rect slot,
  bool traditional,
) async {
  final item = items[index];
  final reduced = MediaQuery.disableAnimationsOf(context);

  final cover = PosterImageWidget(
    posterUrl: item.posterUrl,
    type: item.type,
    fit: BoxFit.contain,
  );
  final binding = BookSpine(
    item: item,
    width: slot.width,
    height: slot.height,
    hitPad: 0,
    simpToTrad: traditional,
  );
  final route = RawDialogRoute<Item>(
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 960),
    pageBuilder: (context, _, _) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.maybePop(context),
      },
      child: Focus(
        autofocus: true,
        child: Material(
          color: AppColors.paperElevated,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: ItemEditorBody(
            itemId: item.id,
            onDetails: () => Navigator.maybePop(context, item),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, anim, _, child) {
      final t = reduced ? 1.0 : anim.value;
      final media = MediaQuery.of(context);
      final bounds = Rect.fromLTRB(
        14 + media.padding.left,
        14 + media.padding.top,
        media.size.width - 14 - media.padding.right,
        media.size.height -
            14 -
            math.max(media.viewInsets.bottom, media.padding.bottom),
      );
      final wide = bounds.width >= 730;
      final keyboard = media.viewInsets.bottom > 0;
      final panelW = wide
          ? math.min(462.0, bounds.width * .48)
          : math.min(540.0, bounds.width);
      final panelH = wide ? math.min(694.0, bounds.height) : bounds.height;
      final gap = wide ? 32.0 : 14.0;
      final coverH = wide
          ? math.min(bounds.height, (bounds.width - panelW - gap) * 1.5)
          : keyboard || bounds.height < 400
          ? 0.0
          : math.min(bounds.height * .39, bounds.width * 1.5);
      final coverW = coverH * 2 / 3;
      final dest = Rect.fromCenter(
        center: wide
            ? bounds.center - Offset((panelW + gap) / 2, 0)
            : Offset(bounds.center.dx, bounds.top + coverH / 2),
        width: coverW,
        height: coverH,
      );
      final panel = wide
          ? Rect.fromLTWH(
              dest.right + gap,
              bounds.center.dy - panelH / 2,
              panelW,
              panelH,
            )
          : Rect.fromLTWH(
              bounds.center.dx - panelW / 2,
              dest.bottom + (coverH == 0 ? 0 : gap),
              panelW,
              math.max(0, panelH - coverH - (coverH == 0 ? 0 : gap)),
            );
      final reveal = const Interval(
        .62,
        1,
        curve: Curves.easeOutCubic,
      ).transform(t);
      return Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-.45, 0),
                radius: 1.1,
                colors: [
                  AppColors.paperBg.withValues(alpha: t),
                  Colors.black.withValues(alpha: .94 * t),
                ],
              ),
            ),
          ),
          GestureDetector(
            key: const ValueKey('editor-backdrop'),
            behavior: HitTestBehavior.opaque,
            onTap: anim.isCompleted ? () => Navigator.maybePop(context) : null,
          ),
          Positioned.fromRect(
            rect: panel.shift(
              Offset(
                wide ? 26 * (1 - reveal) : 0,
                wide ? 0 : 20 * (1 - reveal),
              ),
            ),
            child: IgnorePointer(
              ignoring: t < 1,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                child: Opacity(opacity: reveal, child: child),
              ),
            ),
          ),
          IgnorePointer(
            child: Offstage(
              offstage: coverH == 0,
              child: _Volume(
                slot: slot,
                destination: dest,
                t: t,
                binding: binding,
                cover: cover,
              ),
            ),
          ),
          if (t == 1 && coverH > 0)
            Positioned.fromRect(
              rect: dest,
              child: Semantics(
                button: true,
                label: item.title,
                child: MouseRegion(
                  cursor: SystemMouseCursors.zoomIn,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => openCoverGallery(
                      context,
                      items,
                      item,
                      (selected) => Navigator.maybePop(context, selected),
                    ),
                    child: const Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.zoom_in,
                            size: 21,
                            color: Colors.white,
                          ),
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
  );
  final selected = await Navigator.of(context, rootNavigator: true).push(route);
  await route.completed;
  return selected;
}

class _Volume extends StatelessWidget {
  const _Volume({
    required this.slot,
    required this.destination,
    required this.t,
    required this.cover,
    required this.binding,
  });
  final Rect slot;
  final Rect destination;
  final double t;
  final Widget binding, cover;

  @override
  Widget build(BuildContext context) {
    double ease(double a, double b) =>
        Interval(a, b, curve: Curves.easeInOut).transform(t);
    final pull = ease(0, .32),
        swing = ease(.26, .79),
        travel = ease(.12, .91),
        settle = ease(.38, .9);
    final h = slot.height, w = h * 2 / 3, d = slot.width;
    final scale =
        1 + (destination.height / h - 1) * (.14 * pull + .86 * settle);
    final x = slot.center.dx * (1 - travel) + destination.left * travel;
    final y =
        slot.center.dy * (1 - travel) +
        destination.center.dy * travel -
        (pull - settle) * math.min(h * .22, slot.top * .45).clamp(0, 55) -
        math.sin(math.pi * travel) * 24;
    // Spine centre is the pivot. Rotate the top, binding and board together.
    Matrix4 pose() => Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -.00045))
      ..scaleByDouble(scale, scale, scale, 1)
      ..rotateZ(-.055 * math.sin(math.pi * travel))
      ..rotateX(-.24 * (pull - settle))
      ..rotateY(math.pi / 2 * (1 - swing))
      ..translateByDouble(0, -h / 2, -d / 2 * swing, 1);
    Widget plane(
      Matrix4 transform,
      double width,
      double height,
      Widget child,
    ) => Positioned(
      left: 0,
      top: 0,
      width: width,
      height: height,
      child: Transform(transform: transform, child: child),
    );
    final corners = BorderRadius.circular(w * .043);
    final shine = math.sin(math.pi * settle);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        plane(
          pose()..translateByDouble(0, 0, d / 2, 1),
          w,
          h,
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              color: Colors.black,
              boxShadow: [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 14 * pull,
                  offset: Offset(4 * pull, 5 * pull),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: corners,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: ClipRRect(borderRadius: corners, child: cover),
                  ),
                  if (shine > 0)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-2 + 3 * settle, -.15),
                          end: Alignment(-1 + 3 * settle, .12),
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: .19 * shine),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (swing < 1)
          plane(
            pose()
              ..translateByDouble(0, 0, -d / 2, 1)
              ..rotateY(-math.pi / 2),
            d,
            h,
            binding,
          ),
        if (pull > settle)
          plane(
            pose()
              ..translateByDouble(0, 0, -d / 2, 1)
              ..rotateX(math.pi / 2),
            w,
            d,
            const CustomPaint(painter: _Pages()),
          ),
      ],
    );
  }
}

class _Pages extends CustomPainter {
  const _Pages();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = PosterInk.paper);
    final ink = Paint()
      ..color = Colors.black26
      ..strokeWidth = .5;
    for (double y = 1; y < size.height; y += 1.6) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), ink);
    }
  }

  @override
  bool shouldRepaint(_Pages oldDelegate) => false;
}

class ShelfPeek extends StatelessWidget {
  const ShelfPeek({
    super.key,
    required this.item,
    required this.slot,
    required this.title,
  });
  final Item item;
  final Rect slot;
  final String title;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = math.min(
      218.0,
      math.min(size.width * .38, size.height * .42),
    );
    final left = slot.right + width + 20 < size.width
        ? slot.right + 14
        : slot.left - 14 - width;
    final height = width * 1.5 + 80;
    return Positioned(
      left: left.clamp(0.0, size.width - width),
      top: (slot.center.dy - height * .58).clamp(
        0.0,
        math.max(0.0, size.height - height),
      ),
      width: width,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 165),
          tween: Tween(begin: 0, end: 1),
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 9 * (1 - v)),
              child: child,
            ),
          ),
          child: Material(
            color: PosterInk.sky,
            elevation: 14,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: const BorderSide(color: PosterInk.gold),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: 2 / 3,
                    child: PosterImageWidget(
                      borderRadius: BorderRadius.circular(7),
                      posterUrl: item.posterUrl,
                      type: item.type,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: PosterInk.paper,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${item.currentUnits} / ${item.totalUnits ?? "?"} ${item.unitLabel}',
                    style: const TextStyle(color: PosterInk.gold, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
