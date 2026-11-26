import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Immutable 2D affine view transform mapping world coordinates <-> screen
/// coordinates:
///   screen = world * scale + offset
///   world  = (screen - offset) / scale
class ViewTransform {
  const ViewTransform({
    required this.scale,
    required this.offset,
  });

  static const double defaultPaddingFactor = 0.94;
  static const double minScaleRatio = 0.85;
  static const double maxScaleRatio = 4.0;

  final double scale;
  final Offset offset;

  Offset toScreen(Offset world) => world * scale + offset;

  Offset toWorld(Offset screen) => (screen - offset) / scale;

  static double computeFitScale(
    Rect worldBounds,
    Size viewport, {
    double paddingFactor = defaultPaddingFactor,
  }) {
    if (viewport.isEmpty || worldBounds.isEmpty) return 1.0;
    final scaleX = viewport.width / worldBounds.width;
    final scaleY = viewport.height / worldBounds.height;
    return math.min(scaleX, scaleY) * paddingFactor;
  }

  static double computeMinScale(double fitScale) => fitScale * minScaleRatio;

  static double computeMaxScale(double fitScale) => fitScale * maxScaleRatio;

  factory ViewTransform.fitToView(
    Rect worldBounds,
    Size viewport, {
    double paddingFactor = defaultPaddingFactor,
  }) {
    final fitScale = computeFitScale(
      worldBounds,
      viewport,
      paddingFactor: paddingFactor,
    );
    final offset = Offset(
      viewport.width / 2 - worldBounds.center.dx * fitScale,
      viewport.height / 2 - worldBounds.center.dy * fitScale,
    );
    return ViewTransform(scale: fitScale, offset: offset);
  }

  /// Clamps [offset] so the map's [worldBounds] always overlap the [viewport]
  /// by at least `min(25% of viewport, scaled map size)` on each axis.
  /// This guarantees the user can never drag the map completely off-screen.
  static Offset clampOffset({
    required Offset offset,
    required double scale,
    required Rect worldBounds,
    required Size viewport,
  }) {
    if (viewport.isEmpty) return offset;

    final scaledWidth = worldBounds.width * scale;
    final scaledHeight = worldBounds.height * scale;

    final marginX = math.min(viewport.width * 0.25, scaledWidth);
    final marginY = math.min(viewport.height * 0.25, scaledHeight);

    final minDx = marginX - worldBounds.right * scale;
    final maxDx = viewport.width - marginX - worldBounds.left * scale;

    final minDy = marginY - worldBounds.bottom * scale;
    final maxDy = viewport.height - marginY - worldBounds.top * scale;

    final clampedDx =
        minDx <= maxDx ? offset.dx.clamp(minDx, maxDx) : (minDx + maxDx) / 2;
    final clampedDy =
        minDy <= maxDy ? offset.dy.clamp(minDy, maxDy) : (minDy + maxDy) / 2;

    return Offset(clampedDx, clampedDy);
  }

  /// Computes a new [ViewTransform] for a combined pan + pinch-to-zoom gesture.
  ///
  /// Zoom-about-focal-point formula:
  ///   At gesture start, `worldFocal = startTransform.toWorld(startFocal)`.
  ///   To keep `worldFocal` pinned under the fingers' current midpoint
  ///   `currentLocalFocal` after scaling to `newScale`, we require:
  ///     worldFocal * newScale + newOffset == currentLocalFocal
  ///   Solving for `newOffset`:
  ///     newOffset = currentLocalFocal - worldFocal * newScale
  ///   Finally, we clamp `newOffset` so the map cannot leave the viewport.
  static ViewTransform zoomAroundFocal({
    required ViewTransform startTransform,
    required Offset worldFocal,
    required Offset currentLocalFocal,
    required double scaleFactor,
    required double minScale,
    required double maxScale,
    required Rect worldBounds,
    required Size viewport,
  }) {
    final newScale =
        (startTransform.scale * scaleFactor).clamp(minScale, maxScale);
    final rawOffset = currentLocalFocal - worldFocal * newScale;
    final clampedOffset = clampOffset(
      offset: rawOffset,
      scale: newScale,
      worldBounds: worldBounds,
      viewport: viewport,
    );
    return ViewTransform(scale: newScale, offset: clampedOffset);
  }
}

/// Owns the live [ViewTransform] and notifies [CustomPainter] directly via
/// [ChangeNotifier] so pan/zoom never rebuilds the widget tree.
class ViewController extends ChangeNotifier {
  ViewController({required this.worldBounds});

  final Rect worldBounds;

  Size _viewportSize = Size.zero;
  bool _initialized = false;
  double _fitScale = 1.0;
  double _minScale = 0.85;
  double _maxScale = 4.0;
  ViewTransform _transform = const ViewTransform(scale: 1.0, offset: Offset.zero);
  String? _highlightedSeatId;
  AnimationController? _animController;

  ViewTransform get transform => _transform;
  Size get viewportSize => _viewportSize;
  double get fitScale => _fitScale;
  double get minScale => _minScale;
  double get maxScale => _maxScale;
  String? get highlightedSeatId => _highlightedSeatId;

  void attachTickerProvider(TickerProvider vsync) {
    if (_animController != null) return;
    _animController = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 350),
    );
  }

  void detachTickerProvider() {
    _animController?.dispose();
    _animController = null;
  }

  void clearHighlight() {
    if (_highlightedSeatId == null) return;
    _highlightedSeatId = null;
    notifyListeners();
  }

  /// Updates the viewport size. On first non-empty layout, fits the map to
  /// view. On subsequent size changes (e.g. screen rotation), keeps the same
  /// world point at the viewport centre and re-clamps.
  void updateViewportSize(Size newSize, {bool notify = true}) {
    if (newSize.isEmpty) return;
    if (_initialized && newSize == _viewportSize) return;

    if (!_initialized) {
      _viewportSize = newSize;
      _fitScale = ViewTransform.computeFitScale(worldBounds, newSize);
      _minScale = ViewTransform.computeMinScale(_fitScale);
      _maxScale = ViewTransform.computeMaxScale(_fitScale);
      _transform = ViewTransform.fitToView(worldBounds, newSize);
      _initialized = true;
    } else {
      final oldCenter = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
      final centerWorld = _transform.toWorld(oldCenter);

      _viewportSize = newSize;
      _fitScale = ViewTransform.computeFitScale(worldBounds, newSize);
      _minScale = ViewTransform.computeMinScale(_fitScale);
      _maxScale = ViewTransform.computeMaxScale(_fitScale);

      final clampedScale = _transform.scale.clamp(_minScale, _maxScale);
      final newCenter = Offset(newSize.width / 2, newSize.height / 2);
      final rawOffset = newCenter - centerWorld * clampedScale;
      final clampedOffset = ViewTransform.clampOffset(
        offset: rawOffset,
        scale: clampedScale,
        worldBounds: worldBounds,
        viewport: newSize,
      );
      _transform = ViewTransform(scale: clampedScale, offset: clampedOffset);
    }

    if (notify) {
      notifyListeners();
    }
  }

  void applyScaleGesture({
    required ViewTransform startTransform,
    required Offset worldFocal,
    required Offset currentLocalFocal,
    required double scaleFactor,
  }) {
    _animController?.stop();
    _highlightedSeatId = null;
    _transform = ViewTransform.zoomAroundFocal(
      startTransform: startTransform,
      worldFocal: worldFocal,
      currentLocalFocal: currentLocalFocal,
      scaleFactor: scaleFactor,
      minScale: _minScale,
      maxScale: _maxScale,
      worldBounds: worldBounds,
      viewport: _viewportSize,
    );
    notifyListeners();
  }

  /// Smoothly animates the camera to [target] (or applies immediately if no
  /// [TickerProvider] is attached, e.g. in unit tests).
  void animateTo(ViewTransform target) {
    final controller = _animController;
    if (controller == null) {
      _transform = target;
      notifyListeners();
      return;
    }

    controller.stop();
    final start = _transform;
    final curved = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    void listener() {
      final t = curved.value;
      _transform = ViewTransform(
        scale: start.scale + (target.scale - start.scale) * t,
        offset: Offset.lerp(start.offset, target.offset, t)!,
      );
      notifyListeners();
    }

    controller.addListener(listener);
    controller.forward(from: 0.0).whenComplete(() {
      controller.removeListener(listener);
      curved.dispose();
    });
  }

  /// Smoothly focuses the camera on [seatRect] (positioned above the bottom
  /// sheet) and optionally highlights [seatId].
  void focusOn(Rect seatRect, {String? seatId}) {
    if (_viewportSize.isEmpty) return;

    final targetScale =
        math.max(_transform.scale, _fitScale * 2.2).clamp(_minScale, _maxScale);
    final isLandscape = _viewportSize.width > _viewportSize.height;
    final targetScreenCenter = Offset(
      _viewportSize.width / 2,
      _viewportSize.height * (isLandscape ? 0.5 : 0.42),
    );
    final rawOffset = targetScreenCenter - seatRect.center * targetScale;
    final clampedOffset = ViewTransform.clampOffset(
      offset: rawOffset,
      scale: targetScale,
      worldBounds: worldBounds,
      viewport: _viewportSize,
    );

    _highlightedSeatId = seatId;
    animateTo(ViewTransform(scale: targetScale, offset: clampedOffset));
  }

  /// Smoothly animates the camera back to the default fit-to-view transform
  /// without touching filter or selection state.
  void resetView() {
    if (_viewportSize.isEmpty) return;
    _highlightedSeatId = null;
    animateTo(ViewTransform.fitToView(worldBounds, _viewportSize));
  }

  @override
  void dispose() {
    _animController?.dispose();
    _animController = null;
    super.dispose();
  }
}
