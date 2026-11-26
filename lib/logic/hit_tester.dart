import 'dart:math' as math;
import 'dart:ui';

import '../models/seat.dart';
import 'seat_layout.dart';
import 'view_transform.dart';

/// Pure hit-testing function: maps a world-space tap [worldPoint] to the
/// matching [Seat] in [layout], or `null` if no seat was hit.
///
/// 1. Direct hits inside a seat's exact [Rect] always win immediately.
/// 2. Otherwise, each seat's [Rect] is inflated by a scale-aware tolerance
///    `max(seatGap / 2, (24.0 / scale - seatSize) / 2)` (capped below half the
///    centre aisle so tapping the aisle still returns `null`), and the nearest
///    seat center wins.
Seat? hitTestSeat({
  required Offset worldPoint,
  required SeatLayout layout,
  required double scale,
}) {
  // 1. Exact rect hit.
  for (final geom in layout.seats) {
    if (geom.rect.contains(worldPoint)) {
      return geom.seat;
    }
  }

  // 2. Inflated edge tolerance hit.
  final rawTolerance = math.max(
    SeatLayout.seatGap / 2,
    (24.0 / scale - SeatLayout.seatSize) / 2,
  );
  final tolerance = math.min(rawTolerance, SeatLayout.aisleWidth / 2 - 2.0);

  Seat? bestSeat;
  double bestDistSq = double.infinity;

  for (final geom in layout.seats) {
    if (geom.rect.inflate(tolerance).contains(worldPoint)) {
      final distSq = (worldPoint - geom.center).distanceSquared;
      if (distSq < bestDistSq) {
        bestDistSq = distSq;
        bestSeat = geom.seat;
      }
    }
  }

  return bestSeat;
}

/// Convenience wrapper that converts [screenPoint] to world coordinates using
/// [transform] before calling [hitTestSeat].
Seat? hitTestScreenPoint({
  required Offset screenPoint,
  required ViewTransform transform,
  required SeatLayout layout,
}) {
  return hitTestSeat(
    worldPoint: transform.toWorld(screenPoint),
    layout: layout,
    scale: transform.scale,
  );
}
