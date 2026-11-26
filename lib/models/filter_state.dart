import 'seat.dart';

/// Filter options for seat visual/booking status.
enum StatusFilter {
  available('Available'),
  selected('Selected'),
  booked('Booked'),
  locked('Locked');

  const StatusFilter(this.label);

  final String label;
}

/// Immutable filter criteria for the cinema seat map.
///
/// Filtering only dims non-matching seats on the Canvas; it never mutates
/// the user's current selection.
class FilterState {
  const FilterState({
    this.types = const {},
    this.statuses = const {},
  });

  final Set<SeatType> types;
  final Set<StatusFilter> statuses;

  bool get isActive => types.isNotEmpty || statuses.isNotEmpty;

  bool matches(Seat seat, Set<String> selectedIds) {
    if (types.isNotEmpty && !types.contains(seat.type)) {
      return false;
    }
    if (statuses.isNotEmpty) {
      final isSelected = selectedIds.contains(seat.id);
      final effectiveStatus = switch (seat.status) {
        SeatStatus.available =>
          isSelected ? StatusFilter.selected : StatusFilter.available,
        SeatStatus.booked => StatusFilter.booked,
        SeatStatus.locked => StatusFilter.locked,
      };
      if (!statuses.contains(effectiveStatus)) {
        return false;
      }
    }
    return true;
  }

  FilterState copyWith({
    Set<SeatType>? types,
    Set<StatusFilter>? statuses,
  }) {
    return FilterState(
      types: types ?? this.types,
      statuses: statuses ?? this.statuses,
    );
  }
}
