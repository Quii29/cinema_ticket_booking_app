import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_seat_data.dart';
import '../logic/seat_layout.dart';
import '../logic/view_transform.dart';
import '../models/seat.dart';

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
