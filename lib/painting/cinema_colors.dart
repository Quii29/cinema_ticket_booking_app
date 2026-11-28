import 'package:flutter/painting.dart';

/// Centralized dark cinema color palette shared across Canvas painting and UI.
abstract final class CinemaColors {
  static const Color background = Color(0xFF12141C);
  static const Color surface = Color(0xFF1A1D28);
  static const Color surfaceBar = Color(0xFF171A24);
  static const Color surfaceElevated = Color(0xFF232838);
  static const Color surfaceOverlay = Color(0xF21A1D28);
  static const Color surfaceOverlayPill = Color(0xE61A1D28);

  static const Color border = Color(0xFF2D3348);
  static const Color borderStrong = Color(0xFF334155);
  static const Color handle = Color(0xFF475569);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFFCBD5E1);
  static const Color textOnCanvas = Color(0xFFECEFF1);

  static const Color amberAccent = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFFEF3C7);
  static const Color highlightBlue = Color(0xFF38BDF8);

  static const Color errorSurface = Color(0xFF3B1D24);
  static const Color errorText = Color(0xFFFCA5A5);

  static const Color screenFill = Color(0xFF263238);
  static const Color screenStroke = Color(0xFF80DEEA);
  static const Color screenGlow = Color(0x3380DEEA);
  static const Color screenLabel = Color(0xFFCFD8DC);
  static const Color rowLabel = Color(0xFF90A4AE);

  static const Color standardFill = Color(0xFF1E3A5F);
  static const Color standardBorder = Color(0xFF64B5F6);

  static const Color vipFill = Color(0xFF3A245B);
  static const Color vipBorder = Color(0xFFCE93D8);

  static const Color coupleFill = Color(0xFF4A2038);
  static const Color coupleBorder = Color(0xFFF48FB1);

  static const Color bookedFill = Color(0xFF252834);
  static const Color bookedBorder = Color(0xFF3E4455);
  static const Color bookedCross = Color(0xFF646D82);

  static const Color lockedFill = Color(0xFF1A1C24);
  static const Color lockedBorder = Color(0xFF455A64);
  static const Color lockedIcon = Color(0xFF78909C);

  static const Color dimmedFill = Color(0x331E293B);
  static const Color dimmedBorder = Color(0x33475569);
  static const Color dimmedSelectedFill = Color(0x33F59E0B);
  static const Color dimmedSelectedBorder = Color(0x99FEF3C7);
}
