/// Seat category determining pricing and visual zone.
enum SeatType {
  standard(price: 80000, label: 'Standard'),
  vip(price: 120000, label: 'VIP'),
  couple(price: 220000, label: 'Couple');

  const SeatType({required this.price, required this.label});

  /// Mock ticket price in VND.
  final int price;

  /// Human-readable zone name.
  final String label;
}

/// Immutable base availability of a seat.
///
/// "Selected" is intentionally NOT a [SeatStatus]; selection lives in a
/// separate set of seat IDs so deselecting always restores the exact prior
/// base status.
enum SeatStatus {
  available,
  booked,
  locked,
}

/// Immutable data model for a single cinema seat (or couple seat).
class Seat {
  const Seat({
    required this.id,
    required this.row,
    required this.number,
    required this.type,
    required this.status,
  });

  final String id;
  final String row;
  final int number;
  final SeatType type;
  final SeatStatus status;

  int get price => type.price;

  bool get isSelectable => status == SeatStatus.available;
}
