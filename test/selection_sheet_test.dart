import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cinema_ticket_booking/models/seat.dart';
import 'package:cinema_ticket_booking/state/providers.dart';
import 'package:cinema_ticket_booking/ui/selection_sheet.dart';

void main() {
  group('SelectionSheet', () {
    testWidgets('shows empty state when no seats selected', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [SelectionSheet()],
              ),
            ),
          ),
        ),
      );

      expect(find.text('0 seats selected'), findsOneWidget);
      expect(find.text('0 đ'), findsOneWidget);
      expect(
        find.text('Tap an available seat on the map to select it.'),
        findsOneWidget,
      );
    });

    testWidgets('displays selected seats, focuses on tap, and removes on close',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seats = container.read(seatsProvider);
      final available =
          seats.where((s) => s.status == SeatStatus.available).take(2).toList();
      final notifier = container.read(selectedSeatIdsProvider.notifier);
      notifier.toggle(available[0]);
      notifier.toggle(available[1]);

      final viewController = container.read(viewControllerProvider);
      viewController.updateViewportSize(const Size(400, 800), notify: false);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [SelectionSheet()],
              ),
            ),
          ),
        ),
      );

      expect(find.text('2 seats selected'), findsOneWidget);
      expect(
        find.text(formatVnd(available[0].price + available[1].price)),
        findsOneWidget,
      );

      // Drag sheet up to ensure list items are visible.
      await tester.drag(find.text('2 seats selected'), const Offset(0, -250));
      await tester.pumpAndSettle();

      // Tap first item -> focuses without changing selection.
      await tester.tap(
        find.text('${available[0].id} • ${formatVnd(available[0].price)}'),
      );
      await tester.pumpAndSettle();
      expect(viewController.highlightedSeatId, available[0].id);
      expect(container.read(selectedSeatIdsProvider).length, 2);

      // Tap View details -> reveals row/seat/type details.
      await tester.tap(find.byTooltip('View details').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Row ${available[0].row}, Seat ${available[0].number} • ${available[0].type.label}',
        ),
        findsOneWidget,
      );

      // Tap remove on first item -> updates provider immediately.
      await tester.tap(find.byTooltip('Remove ${available[0].id}'));
      await tester.pumpAndSettle();
      expect(container.read(selectedSeatIdsProvider).length, 1);
      expect(find.text('1 seat selected'), findsOneWidget);
    });

    testWidgets('SelectionSidePanel collapses and removes in landscape',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seats = container.read(seatsProvider);
      final available =
          seats.where((s) => s.status == SeatStatus.available).take(2).toList();
      container.read(selectedSeatIdsProvider.notifier).toggle(available[0]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  Expanded(child: SizedBox()),
                  SelectionSidePanel(),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('1 seat selected'), findsOneWidget);

      // Collapse side panel.
      await tester.tap(find.byTooltip('Collapse tickets'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      // Expand side panel again.
      await tester.tap(find.byTooltip('Expand tickets'));
      await tester.pumpAndSettle();
      expect(find.text('1 seat selected'), findsOneWidget);
    });
  });
}
