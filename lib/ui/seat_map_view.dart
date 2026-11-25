import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/view_transform.dart';
import '../painting/cinema_painter.dart';
import '../state/providers.dart';

class SeatMapView extends ConsumerStatefulWidget {
  const SeatMapView({super.key});

  @override
  ConsumerState<SeatMapView> createState() => _SeatMapViewState();
}

class _SeatMapViewState extends ConsumerState<SeatMapView> {
  ViewTransform? _startTransform;
  Offset? _worldFocal;

  void _onScaleStart(ScaleStartDetails details, ViewController controller) {
    _startTransform = controller.transform;
    _worldFocal = controller.transform.toWorld(details.localFocalPoint);
  }

  void _onScaleUpdate(ScaleUpdateDetails details, ViewController controller) {
    final startTransform = _startTransform;
    final worldFocal = _worldFocal;
    if (startTransform == null || worldFocal == null) return;

    controller.applyScaleGesture(
      startTransform: startTransform,
      worldFocal: worldFocal,
      currentLocalFocal: details.localFocalPoint,
      scaleFactor: details.scale,
    );
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _startTransform = null;
    _worldFocal = null;
  }

  @override
  Widget build(BuildContext context) {
    final layout = ref.watch(seatLayoutProvider);
    final viewController = ref.watch(viewControllerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        viewController.updateViewportSize(
          constraints.biggest,
          notify: false,
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) => _onScaleStart(details, viewController),
          onScaleUpdate: (details) => _onScaleUpdate(details, viewController),
          onScaleEnd: _onScaleEnd,
          child: CustomPaint(
            painter: CinemaPainter(
              layout: layout,
              viewController: viewController,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}
