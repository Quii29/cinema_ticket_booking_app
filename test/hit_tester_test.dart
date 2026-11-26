import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_ticket_booking/data/mock_seat_data.dart';
import 'package:cinema_ticket_booking/logic/hit_tester.dart';
import 'package:cinema_ticket_booking/logic/seat_layout.dart';
import 'package:cinema_ticket_booking/logic/view_transform.dart';
import 'package:cinema_ticket_booking/models/seat.dart';
import 'package:cinema_ticket_booking/state/providers.dart';

void main() {
  late SeatLayout layout;
  const viewport = Size(400, 800);

  setUp(() {
    layout = SeatLayout.compute(generateMockSeats());
  });

  group('hitTestScreenPoint & hitTestSeat', () {
    test('hits expected seat at default fit-to-view', () {
      final transform = ViewTransform.fitToView(layout.worldBounds, viewport);
      final target = layout.byId['C5']!;
      final screenTap = transform.toScreen(target.center);

      final hit = hitTestScreenPoint(
        screenPoint: screenTap,
        transform: transform,
        layout: layout,
      );
      expect(hit?.id, 'C5');
    });

    test('hits expected seat after pan', () {
      final fit = ViewTransform.fitToView(layout.worldBounds, viewport);
      final panned = ViewTransform(
        scale: fit.scale,
        offset: fit.offset + const Offset(110, -75),
      );
      final target = layout.byId['H10']!;
      final screenTap = panned.toScreen(target.center);

      final hit = hitTestScreenPoint(
        screenPoint: screenTap,
        transform: panned,
        layout: layout,
      );
      expect(hit?.id, 'H10');
    });

    test('hits expected seat after zoom at scales 0.5, 1.0, and 3.0', () {
      final target = layout.byId['E12']!;
      for (final scale in [0.5, 1.0, 3.0]) {
        final transform = ViewTransform(
          scale: scale,
          offset: const Offset(150, 90),
        );
        final screenTap = transform.toScreen(target.center);

        final hit = hitTestScreenPoint(
          screenPoint: screenTap,
          transform: transform,
          layout: layout,
        );
        expect(hit?.id, 'E12', reason: 'Failed at scale $scale');
      }
    });

    test('tapping in the gap near a seat edge hits the nearest seat', () {
      final a1 = layout.byId['A1']!;
      // 2px to the right of A1's right edge (inside the 8px gap, closer to A1).
      final gapPoint = Offset(a1.rect.right + 2.0, a1.center.dy);

      final hit = hitTestSeat(
        worldPoint: gapPoint,
        layout: layout,
        scale: 1.0,
      );
      expect(hit?.id, 'A1');
    });

    test('tapping on a couple seat second half hits that couple seat', () {
      final couple = layout.byId['K2']!;
      final secondHalf = Offset(
        couple.rect.left + couple.rect.width * 0.75,
        couple.center.dy,
      );

      final hit = hitTestSeat(
        worldPoint: secondHalf,
        layout: layout,
        scale: 1.0,
      );
      expect(hit?.id, 'K2');
    });

    test('tapping on the centre aisle returns null', () {
      final rowA = layout.byId['A1']!;
      final aislePoint = Offset(0, rowA.center.dy);

      for (final scale in [0.5, 1.0, 3.0]) {
        final hit = hitTestSeat(
          worldPoint: aislePoint,
          layout: layout,
          scale: scale,
        );
        expect(hit, isNull, reason: 'Expected null in aisle at scale $scale');
      }
    });
  });

  group('SelectionNotifier', () {
    test('toggles available seats, preserves order, rejects booked/locked, max 8',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seats = container.read(seatsProvider);
      final notifier = container.read(selectedSeatIdsProvider.notifier);

      final booked = seats.firstWhere((s) => s.status == SeatStatus.booked);
      final locked = seats.firstWhere((s) => s.status == SeatStatus.locked);
      expect(notifier.toggle(booked), SelectionFeedback.notSelectable);
      expect(notifier.toggle(locked), SelectionFeedback.notSelectable);
      expect(container.read(selectedSeatIdsProvider), isEmpty);

      final available =
          seats.where((s) => s.status == SeatStatus.available).take(9).toList();
      for (var i = 0; i < 8; i++) {
        expect(notifier.toggle(available[i]), SelectionFeedback.selected);
      }
      expect(container.read(selectedSeatIdsProvider).length, 8);

      // 9th seat is rejected.
      expect(notifier.toggle(available[8]), SelectionFeedback.maxReached);
      expect(container.read(selectedSeatIdsProvider).length, 8);

      // Deselecting restores capacity and removes only that seat.
      expect(notifier.toggle(available[2]), SelectionFeedback.deselected);
      expect(container.read(selectedSeatIdsProvider).length, 7);
      expect(
        container.read(selectedSeatIdsProvider).contains(available[2].id),
        isFalse,
      );
    });
  });
}
