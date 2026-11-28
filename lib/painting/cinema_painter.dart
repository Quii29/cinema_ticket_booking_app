import 'package:flutter/rendering.dart';

import '../logic/seat_layout.dart';
import '../logic/view_transform.dart';
import '../models/seat.dart';
import 'cinema_colors.dart';

/// Pre-allocated [Paint], [Path], and laid-out [TextPainter] resources for
/// [CinemaPainter], created once per [SeatLayout] so neither widget rebuilds
/// nor [CinemaPainter.paint] allocate graphics objects.
class CinemaPainterCache {
  CinemaPainterCache(SeatLayout layout)
      : screenPath = _buildScreenPath(layout.screenRect),
        screenLabelPainter = _buildTextPainter(
          'SCREEN',
          const TextStyle(
            color: Color(0xFFCFD8DC),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 3.0,
          ),
        ),
        zonePainters = {
          for (final z in layout.zoneLabels)
            z.label: _buildTextPainter(
              z.label,
              TextStyle(
                color: _zoneAccentColor(z.type),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
              ),
            ),
        },
        rowPainters = {
          for (final r in layout.rowLabels)
            r.row: _buildTextPainter(
              r.row,
              const TextStyle(
                color: Color(0xFF90A4AE),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
        },
        seatPainters = {
          for (final s in layout.seats)
            s.seat.id: _buildTextPainter(
              s.seat.id,
              const TextStyle(
                color: Color(0xFFECEFF1),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
        };

  final Paint bgPaint = Paint()..color = CinemaColors.background;

  final Paint screenFillPaint = Paint()..color = CinemaColors.screenFill;
  final Paint screenStrokePaint = Paint()
    ..color = CinemaColors.screenStroke
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  final Paint screenGlowPaint = Paint()
    ..color = CinemaColors.screenGlow
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6.0;

  final Paint standardFillPaint = Paint()..color = const Color(0xFF1E3A5F);
  final Paint standardBorderPaint = Paint()
    ..color = const Color(0xFF64B5F6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint vipFillPaint = Paint()..color = const Color(0xFF3A245B);
  final Paint vipBorderPaint = Paint()
    ..color = const Color(0xFFCE93D8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint coupleFillPaint = Paint()..color = const Color(0xFF4A2038);
  final Paint coupleBorderPaint = Paint()
    ..color = const Color(0xFFF48FB1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint selectedFillPaint = Paint()..color = const Color(0xFFF59E0B);
  final Paint selectedBorderPaint = Paint()
    ..color = const Color(0xFFFEF3C7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;
  final Paint selectedCheckPaint = Paint()
    ..color = const Color(0xFF12141C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round;

  final Paint bookedFillPaint = Paint()..color = const Color(0xFF252834);
  final Paint bookedBorderPaint = Paint()
    ..color = const Color(0xFF3E4455)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  final Paint bookedCrossPaint = Paint()
    ..color = const Color(0xFF646D82)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;

  final Paint lockedFillPaint = Paint()..color = const Color(0xFF1A1C24);
  final Paint lockedBorderPaint = Paint()
    ..color = const Color(0xFF455A64)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  final Paint lockedIconPaint = Paint()
    ..color = const Color(0xFF78909C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint highlightRingPaint = Paint()
    ..color = const Color(0xFF38BDF8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;

  final Paint dimmedFillPaint = Paint()..color = const Color(0x331E293B);
  final Paint dimmedBorderPaint = Paint()
    ..color = const Color(0x33475569)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  final Paint dimmedSelectedFillPaint = Paint()
    ..color = const Color(0x33F59E0B);
  final Paint dimmedSelectedBorderPaint = Paint()
    ..color = const Color(0x99FEF3C7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  final Path screenPath;
  final TextPainter screenLabelPainter;
  final Map<String, TextPainter> zonePainters;
  final Map<String, TextPainter> rowPainters;
  final Map<String, TextPainter> seatPainters;

  static Path _buildScreenPath(Rect rect) {
    return Path()
      ..moveTo(rect.left + 18, rect.top)
      ..lineTo(rect.right - 18, rect.top)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..close();
  }

  static TextPainter _buildTextPainter(String text, TextStyle style) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  static Color _zoneAccentColor(SeatType type) {
    switch (type) {
      case SeatType.standard:
        return const Color(0xFF64B5F6);
      case SeatType.vip:
        return const Color(0xFFCE93D8);
      case SeatType.couple:
        return const Color(0xFFF48FB1);
    }
  }
}

/// Draws the entire cinema auditorium (screen, zone labels, row letters, and
/// all seats) onto a single Canvas using pre-allocated [CinemaPainterCache].
class CinemaPainter extends CustomPainter {
  CinemaPainter({
    required this.layout,
    required this.cache,
    required this.viewController,
    this.selectedIds = const {},
    this.hasActiveFilter = false,
    this.matchingIds = const {},
  }) : super(repaint: viewController);

  final SeatLayout layout;
  final CinemaPainterCache cache;
  final ViewController viewController;
  final Set<String> selectedIds;
  final bool hasActiveFilter;
  final Set<String> matchingIds;

  static const double _labelZoomThreshold = 0.75;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPaint(cache.bgPaint);
    if (size.isEmpty) return;

    final transform = viewController.transform;
    final scale = transform.scale;
    final offset = transform.offset;

    // Visible world-space bounds for culling (scalar math, zero Rect allocation).
    // Include a generous margin so seats never pop out before reaching the edge.
    const cullMargin = 120.0;
    final visLeft = -offset.dx / scale - cullMargin;
    final visTop = -offset.dy / scale - cullMargin;
    final visRight = (size.width - offset.dx) / scale + cullMargin;
    final visBottom = (size.height - offset.dy) / scale + cullMargin;

    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    // 1. Screen.
    canvas.drawPath(cache.screenPath, cache.screenGlowPaint);
    canvas.drawPath(cache.screenPath, cache.screenFillPaint);
    canvas.drawPath(cache.screenPath, cache.screenStrokePaint);
    _paintCenteredText(
      canvas,
      cache.screenLabelPainter,
      layout.screenRect.center,
    );

    // 2. Zone labels.
    for (final zone in layout.zoneLabels) {
      final tp = cache.zonePainters[zone.label];
      if (tp != null) {
        _paintCenteredText(canvas, tp, zone.center);
      }
    }

    // 3. Row letters on both sides.
    for (final rowLabel in layout.rowLabels) {
      final tp = cache.rowPainters[rowLabel.row];
      if (tp != null) {
        _paintCenteredText(canvas, tp, rowLabel.leftCenter);
        _paintCenteredText(canvas, tp, rowLabel.rightCenter);
      }
    }

    // 4. Seats (culled to visible world bounds).
    final showSeatLabels = scale >= _labelZoomThreshold;
    for (final geom in layout.seats) {
      final r = geom.rect;
      if (r.right < visLeft ||
          r.left > visRight ||
          r.bottom < visTop ||
          r.top > visBottom) {
        continue;
      }
      _paintSeat(canvas, geom, showSeatLabels);
    }

    canvas.restore();
  }

  void _paintSeat(Canvas canvas, SeatGeometry geom, bool showSeatLabels) {
    final seat = geom.seat;
    final isSelected = selectedIds.contains(seat.id);
    final isDimmed = hasActiveFilter && !matchingIds.contains(seat.id);

    if (isDimmed) {
      if (isSelected) {
        canvas.drawRRect(geom.rrect, cache.dimmedSelectedFillPaint);
        canvas.drawRRect(geom.rrect, cache.dimmedSelectedBorderPaint);
      } else {
        canvas.drawRRect(geom.rrect, cache.dimmedFillPaint);
        canvas.drawRRect(geom.rrect, cache.dimmedBorderPaint);
      }
      if (viewController.highlightedSeatId == seat.id) {
        canvas.drawRRect(geom.rrect, cache.highlightRingPaint);
      }
      return;
    }

    if (isSelected) {
      canvas.drawRRect(geom.rrect, cache.selectedFillPaint);
      canvas.drawRRect(geom.rrect, cache.selectedBorderPaint);
      _paintCheckmark(canvas, geom.center);
    } else {
      switch (seat.status) {
        case SeatStatus.available:
          canvas.drawRRect(geom.rrect, _fillForType(seat.type));
          canvas.drawRRect(geom.rrect, _borderForType(seat.type));
          if (showSeatLabels) {
            final tp = cache.seatPainters[seat.id];
            if (tp != null) {
              _paintCenteredText(canvas, tp, geom.center);
            }
          }
        case SeatStatus.booked:
          canvas.drawRRect(geom.rrect, cache.bookedFillPaint);
          canvas.drawRRect(geom.rrect, cache.bookedBorderPaint);
          _paintCross(canvas, geom.center);
        case SeatStatus.locked:
          canvas.drawRRect(geom.rrect, cache.lockedFillPaint);
          canvas.drawRRect(geom.rrect, cache.lockedBorderPaint);
          _paintLockedSlash(canvas, geom.center);
      }
    }

    if (viewController.highlightedSeatId == seat.id) {
      canvas.drawRRect(geom.rrect, cache.highlightRingPaint);
    }
  }

  Paint _fillForType(SeatType type) {
    switch (type) {
      case SeatType.standard:
        return cache.standardFillPaint;
      case SeatType.vip:
        return cache.vipFillPaint;
      case SeatType.couple:
        return cache.coupleFillPaint;
    }
  }

  Paint _borderForType(SeatType type) {
    switch (type) {
      case SeatType.standard:
        return cache.standardBorderPaint;
      case SeatType.vip:
        return cache.vipBorderPaint;
      case SeatType.couple:
        return cache.coupleBorderPaint;
    }
  }

  void _paintCheckmark(Canvas canvas, Offset c) {
    canvas.drawLine(
      Offset(c.dx - 6, c.dy),
      Offset(c.dx - 1, c.dy + 5),
      cache.selectedCheckPaint,
    );
    canvas.drawLine(
      Offset(c.dx - 1, c.dy + 5),
      Offset(c.dx + 7, c.dy - 5),
      cache.selectedCheckPaint,
    );
  }

  void _paintCross(Canvas canvas, Offset c) {
    const r = 6.0;
    canvas.drawLine(
      Offset(c.dx - r, c.dy - r),
      Offset(c.dx + r, c.dy + r),
      cache.bookedCrossPaint,
    );
    canvas.drawLine(
      Offset(c.dx + r, c.dy - r),
      Offset(c.dx - r, c.dy + r),
      cache.bookedCrossPaint,
    );
  }

  void _paintLockedSlash(Canvas canvas, Offset c) {
    const r = 6.5;
    canvas.drawCircle(c, r, cache.lockedIconPaint);
    canvas.drawLine(
      Offset(c.dx - r * 0.7, c.dy + r * 0.7),
      Offset(c.dx + r * 0.7, c.dy - r * 0.7),
      cache.lockedIconPaint,
    );
  }

  void _paintCenteredText(Canvas canvas, TextPainter tp, Offset center) {
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CinemaPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.cache != cache ||
        oldDelegate.viewController != viewController ||
        oldDelegate.selectedIds != selectedIds ||
        oldDelegate.hasActiveFilter != hasActiveFilter ||
        oldDelegate.matchingIds != matchingIds;
  }
}
