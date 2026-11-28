import 'package:material_ui/material_ui.dart';

import '../painting/cinema_colors.dart';

class LegendPanel extends StatefulWidget {
  const LegendPanel({super.key});

  @override
  State<LegendPanel> createState() => _LegendPanelState();
}

class _LegendPanelState extends State<LegendPanel> {
  bool _expanded = false;

  static const _shadow = [
    BoxShadow(
      color: Color(0x66000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (!_expanded) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: _shadow,
        ),
        child: Material(
          color: CinemaColors.surfaceOverlayPill,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _expanded = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CinemaColors.borderStrong),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: CinemaColors.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Legend',
                    style: TextStyle(
                      color: CinemaColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 224,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CinemaColors.surfaceOverlay,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CinemaColors.borderStrong),
        boxShadow: _shadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Legend',
                style: TextStyle(
                  color: CinemaColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: () => setState(() => _expanded = false),
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: CinemaColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _LegendRow(
            fill: CinemaColors.standardFill,
            border: CinemaColors.standardBorder,
            label: 'Available',
          ),
          const _LegendRow(
            fill: CinemaColors.amberAccent,
            border: CinemaColors.amberLight,
            icon: Icons.check,
            iconColor: CinemaColors.background,
            label: 'Selected',
          ),
          const _LegendRow(
            fill: CinemaColors.bookedFill,
            border: CinemaColors.bookedBorder,
            icon: Icons.close,
            iconColor: CinemaColors.bookedCross,
            label: 'Booked',
          ),
          const _LegendRow(
            fill: CinemaColors.lockedFill,
            border: CinemaColors.lockedBorder,
            icon: Icons.block,
            iconColor: CinemaColors.lockedIcon,
            label: 'Locked',
          ),
          const Divider(height: 14, color: CinemaColors.border),
          const _LegendRow(
            fill: CinemaColors.standardFill,
            border: CinemaColors.standardBorder,
            label: 'Standard • 80.000 đ',
          ),
          const _LegendRow(
            fill: CinemaColors.vipFill,
            border: CinemaColors.vipBorder,
            label: 'VIP • 120.000 đ',
          ),
          const _LegendRow(
            fill: CinemaColors.coupleFill,
            border: CinemaColors.coupleBorder,
            label: 'Couple • 220.000 đ',
            isWide: true,
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.fill,
    required this.border,
    required this.label,
    this.icon,
    this.iconColor,
    this.isWide = false,
  });

  final Color fill;
  final Color border;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: isWide ? 26 : 18,
            height: 18,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: border, width: 1.4),
            ),
            child: icon != null
                ? Icon(icon, size: 12, color: iconColor)
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: CinemaColors.textMuted,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
