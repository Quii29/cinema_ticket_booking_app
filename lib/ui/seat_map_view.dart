import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/hit_tester.dart';
import '../logic/seat_layout.dart';
import '../logic/view_transform.dart';
import '../painting/cinema_painter.dart';
import '../state/providers.dart';

class SeatMapView extends ConsumerStatefulWidget {
  const SeatMapView({super.key});

  @override
  ConsumerState<SeatMapView> createState() => _SeatMapViewState();
}

class _SeatMapViewState extends ConsumerState<SeatMapView>
    with SingleTickerProviderStateMixin {
  ViewTransform? _startTransform;
  Offset? _worldFocal;
  double _baseScale = 1.0;
  int _lastPointerCount = 0;
  ViewController? _attachedController;

  @override
  void dispose() {
    _attachedController?.detachTickerProvider(this);
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details, ViewController controller) {
    _startTransform = controller.transform;
    _worldFocal = controller.transform.toWorld(details.localFocalPoint);
    _baseScale = 1.0;
    _lastPointerCount = details.pointerCount;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, ViewController controller) {
    // Re-anchor cleanly if finger count changes mid-gesture (e.g. 1->2 or 2->1)
    // so the focal point never jumps.
    if (details.pointerCount != _lastPointerCount) {
      _startTransform = controller.transform;
      _worldFocal = controller.transform.toWorld(details.localFocalPoint);
      _baseScale = details.scale == 0 ? 1.0 : details.scale;
      _lastPointerCount = details.pointerCount;
      return;
    }

    final startTransform = _startTransform;
    final worldFocal = _worldFocal;
    if (startTransform == null || worldFocal == null) return;

    final relativeScale = _baseScale == 0 ? details.scale : details.scale / _baseScale;
    controller.applyScaleGesture(
      startTransform: startTransform,
      worldFocal: worldFocal,
      currentLocalFocal: details.localFocalPoint,
      scaleFactor: relativeScale,
    );
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _startTransform = null;
    _worldFocal = null;
    _baseScale = 1.0;
    _lastPointerCount = 0;
  }

  void _onTapUp(
    TapUpDetails details,
    SeatLayout layout,
    ViewController controller,
  ) {
    final seat = hitTestScreenPoint(
      screenPoint: details.localPosition,
      transform: controller.transform,
      layout: layout,
    );
    if (seat == null) {
      controller.clearHighlight();
      return;
    }

    controller.clearHighlight();
    final feedback = ref.read(selectedSeatIdsProvider.notifier).toggle(seat);
    if (feedback == SelectionFeedback.maxReached && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Maximum $maxSelectedSeats seats can be selected'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(seatLayoutProvider);
    final cache = ref.watch(cinemaPainterCacheProvider);
    final viewController = ref.watch(viewControllerProvider);
    final selectedIds = ref.watch(selectedSeatIdsProvider);
    final filter = ref.watch(filterProvider);
    final matchingIds = ref.watch(matchingSeatIdsProvider);

    if (_attachedController != viewController) {
      _attachedController?.detachTickerProvider(this);
      viewController.attachTickerProvider(this);
      _attachedController = viewController;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        viewController.updateViewportSize(
          constraints.biggest,
          notify: false,
        );

        return Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              final scaleFactor = event.scrollDelta.dy < 0 ? 1.12 : 0.89;
              final startTransform = viewController.transform;
              final worldFocal = startTransform.toWorld(event.localPosition);
              viewController.applyScaleGesture(
                startTransform: startTransform,
                worldFocal: worldFocal,
                currentLocalFocal: event.localPosition,
                scaleFactor: scaleFactor,
              );
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _onTapUp(details, layout, viewController),
            onScaleStart: (details) => _onScaleStart(details, viewController),
            onScaleUpdate: (details) => _onScaleUpdate(details, viewController),
            onScaleEnd: _onScaleEnd,
            child: RepaintBoundary(
              child: ClipRect(
                child: CustomPaint(
                  painter: CinemaPainter(
                    layout: layout,
                    cache: cache,
                    viewController: viewController,
                    selectedIds: selectedIds,
                    hasActiveFilter: filter.isActive,
                    matchingIds: matchingIds,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
