import 'package:material_ui/material_ui.dart';

class LegendPanel extends StatefulWidget {
  const LegendPanel({super.key});

  @override
  State<LegendPanel> createState() => _LegendPanelState();
}

class _LegendPanelState extends State<LegendPanel> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (!_expanded) {
      return Material(
        color: const Color(0xE61A1D28),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _expanded = true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 16, color: Color(0xFF94A3B8)),
                SizedBox(width: 6),
                Text(
                  'Legend',
                  style: TextStyle(
                    color: Color(0xFFF1F5F9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xF21A1D28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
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
                  color: Color(0xFFF1F5F9),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: () => setState(() => _expanded = false),
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _LegendRow(
            fill: Color(0xFF1E3A5F),
            border: Color(0xFF64B5F6),
            label: 'Available',
          ),
          const _LegendRow(
            fill: Color(0xFFF59E0B),
            border: Color(0xFFFEF3C7),
            icon: Icons.check,
            iconColor: Color(0xFF12141C),
            label: 'Selected',
          ),
          const _LegendRow(
            fill: Color(0xFF252834),
            border: Color(0xFF3E4455),
            icon: Icons.close,
            iconColor: Color(0xFF646D82),
            label: 'Booked',
          ),
          const _LegendRow(
            fill: Color(0xFF1A1C24),
            border: Color(0xFF455A64),
            icon: Icons.block,
            iconColor: Color(0xFF78909C),
            label: 'Locked',
          ),
          const Divider(height: 14, color: Color(0xFF2D3348)),
          const _LegendRow(
            fill: Color(0xFF1E3A5F),
            border: Color(0xFF64B5F6),
            label: 'Standard • 80.000 đ',
          ),
          const _LegendRow(
            fill: Color(0xFF3A245B),
            border: Color(0xFFCE93D8),
            label: 'VIP • 120.000 đ',
          ),
          const _LegendRow(
            fill: Color(0xFF4A2038),
            border: Color(0xFFF48FB1),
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
                color: Color(0xFFCBD5E1),
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
