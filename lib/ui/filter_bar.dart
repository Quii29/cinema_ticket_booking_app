import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/filter_state.dart';
import '../models/seat.dart';
import '../state/providers.dart';

class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);
    final matchingIds = ref.watch(matchingSeatIdsProvider);
    final notifier = ref.read(filterProvider.notifier);

    final chips = <Widget>[
      for (final type in SeatType.values)
        _FilterPill(
          label: type.label,
          selected: filter.types.contains(type),
          onTap: () => notifier.toggleType(type),
        ),
      for (final status in StatusFilter.values)
        _FilterPill(
          label: status.label,
          selected: filter.statuses.contains(status),
          onTap: () => notifier.toggleStatus(status),
        ),
      if (filter.isActive)
        TextButton.icon(
          onPressed: notifier.clear,
          icon: const Icon(Icons.clear, size: 16, color: Color(0xFFFCA5A5)),
          label: const Text(
            'Clear',
            style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 32),
          ),
        ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 44,
          color: const Color(0xFF171A24),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: chips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) => chips[index],
          ),
        ),
        if (filter.isActive && matchingIds.isEmpty)
          Container(
            width: double.infinity,
            color: const Color(0xFF3B1D24),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'No seats match the current filter.',
                    style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: notifier.clear,
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF59E0B) : const Color(0xFF232838),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFF334155),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF12141C)
                  : const Color(0xFFE2E8F0),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
