import 'package:flutter/rendering.dart';

import '../logic/seat_layout.dart';
import '../logic/view_transform.dart';
import '../models/seat.dart';

/// Draws the entire cinema auditorium (screen, zone labels, row letters, and
/// all seats) onto a single Canvas.
///
/// All [Paint], [Path], and [TextPainter] objects are pre-allocated in the
/// constructor so [paint] performs zero heap allocations.
class CinemaPainter extends CustomPainter {
  CinemaPainter({
    required this.layout,
    required this.viewController,
    this.selectedIds = const {},
    this.hasActiveFilter = false,
    this.matchingIds = const {},
  })  : _screenPath = _buildScreenPath(layout.screenRect),
        _screenLabelPainter = _buildTextPainter(
          'SCREEN',
          const TextStyle(
            color: Color(0xFFCFD8DC),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 3.0,
          ),
        ),
        _zonePainters = {
          for (final z in layout.zoneLabels)
            z.label: _buildTextPainter(
              z.label,
              TextStyle(
                color: _zoneAccentColor(z.type),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
        },
        _rowPainters = {
          for (final r in layout.rowLabels)
            r.row: _buildTextPainter(
              r.row,
              const TextStyle(
                color: Color(0xFF90A4AE),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
        },
        _seatPainters = {
          for (final s in layout.seats)
            s.seat.id: _buildTextPainter(
              s.seat.id,
              const TextStyle(
                color: Color(0xFFECEFF1),
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
        },
        super(repaint: viewController);

  final SeatLayout layout;
  final ViewController viewController;
  final Set<String> selectedIds;
  final bool hasActiveFilter;
  final Set<String> matchingIds;

  static const double _labelZoomThreshold = 0.75;

  // Cached Paints (zero allocations in paint()).
  final Paint _bgPaint = Paint()..color = const Color(0xFF12141C);

  final Paint _screenFillPaint = Paint()..color = const Color(0xFF263238);
  final Paint _screenStrokePaint = Paint()
    ..color = const Color(0xFF80DEEA)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  // Available seat paints per zone.
  final Paint _standardFillPaint = Paint()..color = const Color(0xFF1E3A5F);
  final Paint _standardBorderPaint = Paint()
    ..color = const Color(0xFF64B5F6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint _vipFillPaint = Paint()..color = const Color(0xFF3A245B);
  final Paint _vipBorderPaint = Paint()
    ..color = const Color(0xFFCE93D8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  final Paint _coupleFillPaint = Paint()..color = const Color(0xFF4A2038);
  final Paint _coupleBorderPaint = Paint()
    ..color = const Color(0xFFF48FB1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  final Paint _coupleDividerPaint = Paint()
    ..color = const Color(0x66F48FB1)
    ..strokeWidth = 1.0;

  // Selected seat paints (warm amber/gold).
  final Paint _selectedFillPaint = Paint()..color = const Color(0xFFF59E0B);
  final Paint _selectedBorderPaint = Paint()
    ..color = const Color(0xFFFEF3C7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;
  final Paint _selectedCheckPaint = Paint()
    ..color = const Color(0xFF12141C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round;

  // Booked seat paints (muted grey + X).
  final Paint _bookedFillPaint = Paint()..color = const Color(0xFF252834);
  final Paint _bookedBorderPaint = Paint()
    ..color = const Color(0xFF3E4455)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  final Paint _bookedCrossPaint = Paint()
    ..color = const Color(0xFF646D82)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;

  // Locked seat paints (dark desaturated + circle-slash).
  final Paint _lockedFillPaint = Paint()..color = const Color(0xFF1A1C24);
  final Paint _lockedBorderPaint = Paint()
    ..color = const Color(0xFF455A64)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  final Paint _lockedIconPaint = Paint()
    ..color = const Color(0xFF78909C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  // Focus highlight ring (drawn on top of the focused seat).
  final Paint _highlightRingPaint = Paint()
    ..color = const Color(0xFF38BDF8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;

  // Dimmed paints for non-matching seats when a filter is active.
  final Paint _dimmedFillPaint = Paint()..color = const Color(0x331E293B);
  final Paint _dimmedBorderPaint = Paint()
    ..color = const Color(0x33475569)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  final Paint _dimmedSelectedFillPaint = Paint()
    ..color = const Color(0x33F59E0B);
  final Paint _dimmedSelectedBorderPaint = Paint()
    ..color = const Color(0x99FEF3C7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  final Path _screenPath;
  final TextPainter _screenLabelPainter;
  final Map<String, TextPainter> _zonePainters;
  final Map<String, TextPainter> _rowPainters;
  final Map<String, TextPainter> _seatPainters;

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

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPaint(_bgPaint);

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
    canvas.drawPath(_screenPath, _screenFillPaint);
    canvas.drawPath(_screenPath, _screenStrokePaint);
    _paintCenteredText(
      canvas,
      _screenLabelPainter,
      layout.screenRect.center,
    );

    // 2. Zone labels.
    for (final zone in layout.zoneLabels) {
      final tp = _zonePainters[zone.label];
      if (tp != null) {
        _paintCenteredText(canvas, tp, zone.center);
      }
    }

    // 3. Row letters on both sides.
    for (final rowLabel in layout.rowLabels) {
      final tp = _rowPainters[rowLabel.row];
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
        canvas.drawRRect(geom.rrect, _dimmedSelectedFillPaint);
        canvas.drawRRect(geom.rrect, _dimmedSelectedBorderPaint);
      } else {
        canvas.drawRRect(geom.rrect, _dimmedFillPaint);
        canvas.drawRRect(geom.rrect, _dimmedBorderPaint);
      }
      if (viewController.highlightedSeatId == seat.id) {
        canvas.drawRRect(geom.rrect, _highlightRingPaint);
      }
      return;
    }

    if (isSelected) {
      canvas.drawRRect(geom.rrect, _selectedFillPaint);
      canvas.drawRRect(geom.rrect, _selectedBorderPaint);
      _paintCheckmark(canvas, geom.center);
    } else {
      switch (seat.status) {
        case SeatStatus.available:
          final fill = _fillForType(seat.type);
          final border = _borderForType(seat.type);
          canvas.drawRRect(geom.rrect, fill);
          canvas.drawRRect(geom.rrect, border);
          if (seat.type == SeatType.couple) {
            canvas.drawLine(
              Offset(geom.center.dx, geom.rect.top + 5),
              Offset(geom.center.dx, geom.rect.bottom - 5),
              _coupleDividerPaint,
            );
          }
          if (showSeatLabels) {
            final tp = _seatPainters[seat.id];
            if (tp != null) {
              _paintCenteredText(canvas, tp, geom.center);
            }
          }
        case SeatStatus.booked:
          canvas.drawRRect(geom.rrect, _bookedFillPaint);
          canvas.drawRRect(geom.rrect, _bookedBorderPaint);
          _paintCross(canvas, geom.center);
        case SeatStatus.locked:
          canvas.drawRRect(geom.rrect, _lockedFillPaint);
          canvas.drawRRect(geom.rrect, _lockedBorderPaint);
          _paintLockedSlash(canvas, geom.center);
      }
    }

    if (viewController.highlightedSeatId == seat.id) {
      canvas.drawRRect(geom.rrect, _highlightRingPaint);
    }
  }

  Paint _fillForType(SeatType type) {
    switch (type) {
      case SeatType.standard:
        return _standardFillPaint;
      case SeatType.vip:
        return _vipFillPaint;
      case SeatType.couple:
        return _coupleFillPaint;
    }
  }

  Paint _borderForType(SeatType type) {
    switch (type) {
      case SeatType.standard:
        return _standardBorderPaint;
      case SeatType.vip:
        return _vipBorderPaint;
      case SeatType.couple:
        return _coupleBorderPaint;
    }
  }

  void _paintCheckmark(Canvas canvas, Offset c) {
    canvas.drawLine(
      Offset(c.dx - 6, c.dy),
      Offset(c.dx - 1, c.dy + 5),
      _selectedCheckPaint,
    );
    canvas.drawLine(
      Offset(c.dx - 1, c.dy + 5),
      Offset(c.dx + 7, c.dy - 5),
      _selectedCheckPaint,
    );
  }

  void _paintCross(Canvas canvas, Offset c) {
    const r = 6.0;
    canvas.drawLine(
      Offset(c.dx - r, c.dy - r),
      Offset(c.dx + r, c.dy + r),
      _bookedCrossPaint,
    );
    canvas.drawLine(
      Offset(c.dx + r, c.dy - r),
      Offset(c.dx - r, c.dy + r),
      _bookedCrossPaint,
    );
  }

  void _paintLockedSlash(Canvas canvas, Offset c) {
    const r = 6.5;
    canvas.drawCircle(c, r, _lockedIconPaint);
    canvas.drawLine(
      Offset(c.dx - r * 0.7, c.dy + r * 0.7),
      Offset(c.dx + r * 0.7, c.dy - r * 0.7),
      _lockedIconPaint,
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
        oldDelegate.viewController != viewController ||
        oldDelegate.selectedIds != selectedIds ||
        oldDelegate.hasActiveFilter != hasActiveFilter ||
        oldDelegate.matchingIds != matchingIds;
  }
}
