import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_ticket_booking/data/mock_seat_data.dart';
import 'package:cinema_ticket_booking/logic/seat_layout.dart';
import 'package:cinema_ticket_booking/models/seat.dart';

void main() {
  group('Mock seat data & SeatLayout', () {
    test('generates 150-250 seats deterministically with booked and locked', () {
      final seatsA = generateMockSeats();
      final seatsB = generateMockSeats();

      expect(seatsA.length, inInclusiveRange(150, 250));
      expect(seatsA.length, 164);

      for (var i = 0; i < seatsA.length; i++) {
        expect(seatsA[i].id, seatsB[i].id);
        expect(seatsA[i].status, seatsB[i].status);
      }

      expect(seatsA.any((s) => s.status == SeatStatus.booked), isTrue);
      expect(seatsA.any((s) => s.status == SeatStatus.locked), isTrue);
      expect(seatsA.any((s) => s.status == SeatStatus.available), isTrue);
    });

    test('no two seat Rects overlap and couple seats are 2 cells wide', () {
      final seats = generateMockSeats();
      final layout = SeatLayout.compute(seats);

      expect(layout.seats.length, seats.length);

      for (var i = 0; i < layout.seats.length; i++) {
        for (var j = i + 1; j < layout.seats.length; j++) {
          final a = layout.seats[i];
          final b = layout.seats[j];
          expect(
            a.rect.overlaps(b.rect),
            isFalse,
            reason: '${a.seat.id} (${a.rect}) overlaps ${b.seat.id} (${b.rect})',
          );
        }
      }

      final standardSeat = layout.seats.firstWhere(
        (g) => g.seat.type == SeatType.standard,
      );
      final coupleSeat = layout.seats.firstWhere(
        (g) => g.seat.type == SeatType.couple,
      );
      expect(coupleSeat.rect.width, greaterThan(standardSeat.rect.width * 1.8));
    });
  });
}
