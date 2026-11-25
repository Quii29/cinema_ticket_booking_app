import 'dart:math';

import '../models/seat.dart';

/// Fixed seed for deterministic mock seat generation.
const int defaultMockSeed = 42;

/// Generates a deterministic cinema auditorium seat list:
/// - Standard: rows A–F, 16 seats/row (96 seats)
/// - VIP:      rows G–J, 14 seats/row (56 seats)
/// - Couple:   rows K–L,  6 couple seats/row (12 couple seats)
/// Total: 164 seats (within the 150–250 requirement).
List<Seat> generateMockSeats({int seed = defaultMockSeed}) {
  final random = Random(seed);
  final seats = <Seat>[];

  void addZone({
    required List<String> rows,
    required int seatsPerRow,
    required SeatType type,
  }) {
    for (final row in rows) {
      for (var number = 1; number <= seatsPerRow; number++) {
        final roll = random.nextDouble();
        final SeatStatus status;
        if (roll < 0.25) {
          status = SeatStatus.booked;
        } else if (roll < 0.29) {
          status = SeatStatus.locked;
        } else {
          status = SeatStatus.available;
        }

        seats.add(
          Seat(
            id: '$row$number',
            row: row,
            number: number,
            type: type,
            status: status,
          ),
        );
      }
    }
  }

  addZone(
    rows: const ['A', 'B', 'C', 'D', 'E', 'F'],
    seatsPerRow: 16,
    type: SeatType.standard,
  );
  addZone(
    rows: const ['G', 'H', 'I', 'J'],
    seatsPerRow: 14,
    type: SeatType.vip,
  );
  addZone(
    rows: const ['K', 'L'],
    seatsPerRow: 6,
    type: SeatType.couple,
  );
  return seats;
}
