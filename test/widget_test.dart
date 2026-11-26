import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cinema_ticket_booking/main.dart';
import 'package:cinema_ticket_booking/models/seat.dart';
import 'package:cinema_ticket_booking/state/providers.dart';

void main() {
  testWidgets('CinemaScreen renders with CustomPaint',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CinemaBookingApp(),
      ),
    );

    expect(find.text('Cinema Seat Map'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('CinemaScreen adapts to portrait and landscape keeping selection',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final available = container
        .read(seatsProvider)
        .firstWhere((s) => s.status == SeatStatus.available);
    container.read(selectedSeatIdsProvider.notifier).toggle(available);

    // Portrait (400x800).
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CinemaBookingApp(),
      ),
    );
    expect(find.text('1 seat selected'), findsOneWidget);

    // Rotate to Landscape (800x400).
    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();

    expect(find.text('1 seat selected'), findsOneWidget);
    expect(container.read(selectedSeatIdsProvider), {available.id});
  });

  testWidgets('Two-finger pinch-to-zoom scales up and down on SeatMapView',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CinemaBookingApp(),
      ),
    );

    final viewController = container.read(viewControllerProvider);
    final initialScale = viewController.transform.scale;

    // Pinch out (two fingers moving apart) -> scale increases.
    final g1 = await tester.startGesture(const Offset(180, 400), pointer: 1);
    final g2 = await tester.startGesture(const Offset(220, 400), pointer: 2);
    await tester.pump();
    await g1.moveBy(const Offset(-60, 0));
    await g2.moveBy(const Offset(60, 0));
    await tester.pump();
    await g1.up();
    await g2.up();
    await tester.pump();

    expect(viewController.transform.scale, greaterThan(initialScale));
  });
}
