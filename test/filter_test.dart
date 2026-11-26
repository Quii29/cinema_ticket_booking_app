import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_ticket_booking/logic/view_transform.dart';
import 'package:cinema_ticket_booking/models/filter_state.dart';
import 'package:cinema_ticket_booking/models/seat.dart';
import 'package:cinema_ticket_booking/state/providers.dart';

void main() {
  group('FilterNotifier & matchingSeatIdsProvider', () {
    test('filters by SeatType and StatusFilter, and clears', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final allSeats = container.read(seatsProvider);
      expect(container.read(matchingSeatIdsProvider).length, allSeats.length);

      // Filter by VIP only.
      container.read(filterProvider.notifier).toggleType(SeatType.vip);
      final vipMatches = container.read(matchingSeatIdsProvider);
      expect(
        vipMatches.length,
        allSeats.where((s) => s.type == SeatType.vip).length,
      );

      // Add StatusFilter.booked -> only booked VIP seats.
      container.read(filterProvider.notifier).toggleStatus(StatusFilter.booked);
      final bookedVipMatches = container.read(matchingSeatIdsProvider);
      expect(
        bookedVipMatches.length,
        allSeats
            .where((s) => s.type == SeatType.vip && s.status == SeatStatus.booked)
            .length,
      );

      // Clear restores all seats.
      container.read(filterProvider.notifier).clear();
      expect(container.read(matchingSeatIdsProvider).length, allSeats.length);
    });

    test('combined filter with no matches returns empty set', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // No seats are selected yet, so filtering by StatusFilter.selected -> 0.
      container
          .read(filterProvider.notifier)
          .toggleStatus(StatusFilter.selected);
      expect(container.read(matchingSeatIdsProvider), isEmpty);
    });

    test('selection survives filtering and ViewController.resetView', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seats = container.read(seatsProvider);
      final stdAvailable = seats.firstWhere(
        (s) => s.type == SeatType.standard && s.status == SeatStatus.available,
      );

      // Select a Standard seat.
      container.read(selectedSeatIdsProvider.notifier).toggle(stdAvailable);
      expect(container.read(selectedSeatIdsProvider), {stdAvailable.id});

      // Filter to Couple only -> stdAvailable does not match, but stays selected.
      container.read(filterProvider.notifier).toggleType(SeatType.couple);
      expect(
        container.read(matchingSeatIdsProvider).contains(stdAvailable.id),
        isFalse,
      );
      expect(container.read(selectedSeatIdsProvider), {stdAvailable.id});

      // Zoom/pan away, then resetView -> camera returns to fitToView,
      // and both filter and selection remain intact.
      final viewController = container.read(viewControllerProvider);
      const viewport = Size(400, 800);
      viewController.updateViewportSize(viewport, notify: false);
      final fit = ViewTransform.fitToView(
        viewController.worldBounds,
        viewport,
        bottomInset: viewport.height * 0.14,
      );

      viewController.applyScaleGesture(
        startTransform: fit,
        worldFocal: Offset.zero,
        currentLocalFocal: const Offset(200, 400),
        scaleFactor: 2.5,
      );
      expect(viewController.transform.scale, greaterThan(fit.scale));

      viewController.resetView();
      expect(viewController.transform.scale, closeTo(fit.scale, 1e-6));
      expect(viewController.transform.offset.dx, closeTo(fit.offset.dx, 1e-6));
      expect(viewController.transform.offset.dy, closeTo(fit.offset.dy, 1e-6));
      expect(container.read(selectedSeatIdsProvider), {stdAvailable.id});
      expect(container.read(filterProvider).types, {SeatType.couple});
    });
  });
}
