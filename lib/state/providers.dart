import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_seat_data.dart';
import '../logic/seat_layout.dart';
import '../logic/view_transform.dart';
import '../models/seat.dart';

const int maxSelectedSeats = 8;

enum SelectionFeedback {
  selected,
  deselected,
  notSelectable,
  maxReached,
}

final seatsProvider = Provider<List<Seat>>((ref) {
  return generateMockSeats();
});

final seatLayoutProvider = Provider<SeatLayout>((ref) {
  final seats = ref.watch(seatsProvider);
  return SeatLayout.compute(seats);
});

final viewControllerProvider = Provider<ViewController>((ref) {
  final layout = ref.watch(seatLayoutProvider);
  final controller = ViewController(worldBounds: layout.worldBounds);
  ref.onDispose(controller.dispose);
  return controller;
});

/// Ordered set of selected seat IDs.
///
/// "Selected" is kept separate from [Seat.status] so deselecting always
/// restores the seat's exact prior base status.
class SelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  SelectionFeedback toggle(Seat seat) {
    if (!seat.isSelectable) {
      return SelectionFeedback.notSelectable;
    }
    if (state.contains(seat.id)) {
      state = {...state}..remove(seat.id);
      return SelectionFeedback.deselected;
    }
    if (state.length >= maxSelectedSeats) {
      return SelectionFeedback.maxReached;
    }
    state = {...state, seat.id};
    return SelectionFeedback.selected;
  }

  void remove(String seatId) {
    if (!state.contains(seatId)) return;
    state = {...state}..remove(seatId);
  }

  void clear() {
    if (state.isEmpty) return;
    state = const {};
  }
}

final selectedSeatIdsProvider =
    NotifierProvider<SelectionNotifier, Set<String>>(SelectionNotifier.new);

final selectedSeatsProvider = Provider<List<Seat>>((ref) {
  final selectedIds = ref.watch(selectedSeatIdsProvider);
  final layout = ref.watch(seatLayoutProvider);
  return [
    for (final id in selectedIds)
      if (layout.byId.containsKey(id)) layout.byId[id]!.seat,
  ];
});

final totalPriceProvider = Provider<int>((ref) {
  final selectedSeats = ref.watch(selectedSeatsProvider);
  var total = 0;
  for (final seat in selectedSeats) {
    total += seat.price;
  }
  return total;
});
