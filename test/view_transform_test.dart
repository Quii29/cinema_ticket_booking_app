import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_ticket_booking/logic/view_transform.dart';

void main() {
  const worldBounds = Rect.fromLTRB(-400, -40, 400, 660);
  const viewport = Size(400, 800);

  group('ViewTransform', () {
    test('toWorld(toScreen(p)) == p and toScreen(toWorld(s)) == s', () {
      const transform = ViewTransform(
        scale: 1.75,
        offset: Offset(120.5, -45.25),
      );
      const worldPoint = Offset(-132.4, 287.6);
      final screenPoint = transform.toScreen(worldPoint);
      final roundTripWorld = transform.toWorld(screenPoint);

      expect(roundTripWorld.dx, closeTo(worldPoint.dx, 1e-9));
      expect(roundTripWorld.dy, closeTo(worldPoint.dy, 1e-9));

      const screenInput = Offset(250.0, 510.0);
      final roundTripScreen =
          transform.toScreen(transform.toWorld(screenInput));
      expect(roundTripScreen.dx, closeTo(screenInput.dx, 1e-9));
      expect(roundTripScreen.dy, closeTo(screenInput.dy, 1e-9));
    });

    test('zooming keeps the world point under the focal point fixed', () {
      final start = ViewTransform.fitToView(worldBounds, viewport);
      final fitScale = start.scale;
      final minScale = ViewTransform.computeMinScale(fitScale);
      final maxScale = ViewTransform.computeMaxScale(fitScale);

      const focalScreen = Offset(280, 320);
      final worldFocal = start.toWorld(focalScreen);

      final zoomed = ViewTransform.zoomAroundFocal(
        startTransform: start,
        worldFocal: worldFocal,
        currentLocalFocal: focalScreen,
        scaleFactor: 2.2,
        minScale: minScale,
        maxScale: maxScale,
        worldBounds: worldBounds,
        viewport: viewport,
      );

      final screenAfter = zoomed.toScreen(worldFocal);
      expect(screenAfter.dx, closeTo(focalScreen.dx, 1e-6));
      expect(screenAfter.dy, closeTo(focalScreen.dy, 1e-6));
    });

    test('clampOffset never lets the map leave the viewport', () {
      const scale = 1.2;
      for (final extremeOffset in const [
        Offset(-10000, -10000),
        Offset(10000, 10000),
        Offset(-10000, 10000),
        Offset(10000, -10000),
      ]) {
        final clamped = ViewTransform.clampOffset(
          offset: extremeOffset,
          scale: scale,
          worldBounds: worldBounds,
          viewport: viewport,
        );
        final screenBounds = Rect.fromLTRB(
          worldBounds.left * scale + clamped.dx,
          worldBounds.top * scale + clamped.dy,
          worldBounds.right * scale + clamped.dx,
          worldBounds.bottom * scale + clamped.dy,
        );
        final viewportRect = Offset.zero & viewport;
        expect(screenBounds.overlaps(viewportRect), isTrue);
      }
    });

    test('scale is clamped between minScale and maxScale', () {
      final start = ViewTransform.fitToView(worldBounds, viewport);
      final minScale = ViewTransform.computeMinScale(start.scale);
      final maxScale = ViewTransform.computeMaxScale(start.scale);

      final zoomedOut = ViewTransform.zoomAroundFocal(
        startTransform: start,
        worldFocal: Offset.zero,
        currentLocalFocal: const Offset(200, 400),
        scaleFactor: 0.01,
        minScale: minScale,
        maxScale: maxScale,
        worldBounds: worldBounds,
        viewport: viewport,
      );
      expect(zoomedOut.scale, closeTo(minScale, 1e-9));

      final zoomedIn = ViewTransform.zoomAroundFocal(
        startTransform: start,
        worldFocal: Offset.zero,
        currentLocalFocal: const Offset(200, 400),
        scaleFactor: 100.0,
        minScale: minScale,
        maxScale: maxScale,
        worldBounds: worldBounds,
        viewport: viewport,
      );
      expect(zoomedIn.scale, closeTo(maxScale, 1e-9));
    });
  });

  group('ViewController', () {
    test('preserves center world point across viewport rotation', () {
      final controller = ViewController(worldBounds: worldBounds);
      controller.updateViewportSize(const Size(400, 800), notify: false);

      final beforeCenterWorld =
          controller.transform.toWorld(const Offset(200, 400));

      controller.updateViewportSize(const Size(800, 400), notify: false);
      final afterCenterWorld =
          controller.transform.toWorld(const Offset(400, 200));

      expect(afterCenterWorld.dx, closeTo(beforeCenterWorld.dx, 1e-6));
      expect(afterCenterWorld.dy, closeTo(beforeCenterWorld.dy, 1e-6));
    });

    test('focusOn zooms in, moves seat into viewport, and sets highlight', () {
      final controller = ViewController(worldBounds: worldBounds);
      controller.updateViewportSize(const Size(400, 800), notify: false);

      const seatRect = Rect.fromLTWH(100, 200, 36, 36);
      controller.focusOn(seatRect, seatId: 'D10');

      expect(controller.highlightedSeatId, 'D10');
      expect(controller.transform.scale, greaterThan(controller.fitScale));

      final screenPos = controller.transform.toScreen(seatRect.center);
      expect(screenPos.dx, inInclusiveRange(0.0, 400.0));
      expect(screenPos.dy, inInclusiveRange(0.0, 800.0));
    });
  });
}
