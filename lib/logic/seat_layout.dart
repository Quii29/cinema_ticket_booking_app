import 'dart:math' as math;
import 'dart:ui';

import '../models/seat.dart';

/// Precomputed world-space geometry for a single seat.
class SeatGeometry {
  const SeatGeometry({
    required this.seat,
    required this.rect,
    required this.rrect,
    required this.center,
  });

  final Seat seat;
  final Rect rect;
  final RRect rrect;
  final Offset center;
}

/// World-space positions for the left and right row letters of a row.
class RowLabelLayout {
  const RowLabelLayout({
    required this.row,
    required this.leftCenter,
    required this.rightCenter,
  });

  final String row;
  final Offset leftCenter;
  final Offset rightCenter;
}

/// World-space position for a zone header label.
class ZoneLabelLayout {
  const ZoneLabelLayout({
    required this.type,
    required this.label,
    required this.center,
  });

  final SeatType type;
  final String label;
  final Offset center;
}

/// Computes and stores the world-space layout for the entire cinema auditorium
/// once, so painting and hit-testing never recompute seat coordinates.
class SeatLayout {
  SeatLayout._({
    required this.seats,
    required this.byId,
    required this.rowLabels,
    required this.zoneLabels,
    required this.screenRect,
    required this.worldBounds,
  });

  static const double seatSize = 36.0;
  static const double seatGap = 8.0;
  static const double rowGap = 10.0;
  static const double aisleWidth = 36.0;
  static const double zoneGap = 40.0;
  static const double cornerRadius = 6.0;
  static const double coupleSeatWidth = seatSize * 2 + seatGap;

  static const double _outerPadding = 40.0;
  static const double _screenHeight = 28.0;
  static const double _screenToFirstZoneGap = 44.0;
  static const double _rowLabelOffset = 28.0;

  final List<SeatGeometry> seats;
  final Map<String, SeatGeometry> byId;
  final List<RowLabelLayout> rowLabels;
  final List<ZoneLabelLayout> zoneLabels;
  final Rect screenRect;
  final Rect worldBounds;

  factory SeatLayout.compute(List<Seat> inputSeats) {
    // Group seats by row while preserving row order.
    final rowsInOrder = <String>[];
    final seatsByRow = <String, List<Seat>>{};
    for (final seat in inputSeats) {
      if (!seatsByRow.containsKey(seat.row)) {
        rowsInOrder.add(seat.row);
        seatsByRow[seat.row] = <Seat>[];
      }
      seatsByRow[seat.row]!.add(seat);
    }

    // Compute the widest row so we can center all rows and the screen around x=0.
    double maxRowWidth = 0;
    for (final row in rowsInOrder) {
      final rowSeats = seatsByRow[row]!;
      final width = _rowWidth(rowSeats);
      if (width > maxRowWidth) {
        maxRowWidth = width;
      }
    }

    final screenWidth = math.max(maxRowWidth * 0.82, 320.0);
    final screenRect = Rect.fromLTWH(
      -screenWidth / 2,
      0,
      screenWidth,
      _screenHeight,
    );

    final geometries = <SeatGeometry>[];
    final byId = <String, SeatGeometry>{};
    final rowLabels = <RowLabelLayout>[];
    final zoneLabels = <ZoneLabelLayout>[];

    double currentY = screenRect.bottom + _screenToFirstZoneGap;
    SeatType? currentZone;

    for (final row in rowsInOrder) {
      final rowSeats = seatsByRow[row]!;
      final zone = rowSeats.first.type;

      if (currentZone != zone) {
        if (currentZone != null) {
          currentY += zoneGap;
        }
        currentZone = zone;
        zoneLabels.add(
          ZoneLabelLayout(
            type: zone,
            label: zone.label.toUpperCase(),
            center: Offset(0, currentY - 18),
          ),
        );
      }

      final rowWidth = _rowWidth(rowSeats);
      final leftEdge = -rowWidth / 2;
      final rightEdge = rowWidth / 2;

      final halfCount = rowSeats.length ~/ 2;
      double cursorX = leftEdge;

      for (var i = 0; i < rowSeats.length; i++) {
        if (i == halfCount) {
          cursorX += aisleWidth - seatGap;
        }
        final seat = rowSeats[i];
        final width = seat.type == SeatType.couple ? coupleSeatWidth : seatSize;
        final rect = Rect.fromLTWH(cursorX, currentY, width, seatSize);
        final rrect = RRect.fromRectAndRadius(
          rect,
          const Radius.circular(cornerRadius),
        );
        final geometry = SeatGeometry(
          seat: seat,
          rect: rect,
          rrect: rrect,
          center: rect.center,
        );
        geometries.add(geometry);
        byId[seat.id] = geometry;

        cursorX += width + seatGap;
      }

      final rowCenterY = currentY + seatSize / 2;
      rowLabels.add(
        RowLabelLayout(
          row: row,
          leftCenter: Offset(leftEdge - _rowLabelOffset, rowCenterY),
          rightCenter: Offset(rightEdge + _rowLabelOffset, rowCenterY),
        ),
      );

      currentY += seatSize + rowGap;
    }

    final halfMax = maxRowWidth / 2 + _rowLabelOffset + _outerPadding;
    final worldBounds = Rect.fromLTRB(
      -halfMax,
      -_outerPadding,
      halfMax,
      currentY - rowGap + _outerPadding,
    );

    return SeatLayout._(
      seats: List.unmodifiable(geometries),
      byId: Map.unmodifiable(byId),
      rowLabels: List.unmodifiable(rowLabels),
      zoneLabels: List.unmodifiable(zoneLabels),
      screenRect: screenRect,
      worldBounds: worldBounds,
    );
  }

  static double _rowWidth(List<Seat> rowSeats) {
    final isCouple = rowSeats.first.type == SeatType.couple;
    final unitWidth = isCouple ? coupleSeatWidth : seatSize;
    final count = rowSeats.length;
    // (count - 2) regular gaps + 1 centre aisle.
    return count * unitWidth + (count - 2) * seatGap + aisleWidth;
  }
}
