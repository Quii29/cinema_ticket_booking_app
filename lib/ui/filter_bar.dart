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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: const Color(0xFF171A24),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final type in SeatType.values) ...[
                  FilterChip(
                    label: Text(type.label),
                    selected: filter.types.contains(type),
                    onSelected: (_) => notifier.toggleType(type),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                ],
                for (final status in StatusFilter.values) ...[
                  FilterChip(
                    label: Text(status.label),
                    selected: filter.statuses.contains(status),
                    onSelected: (_) => notifier.toggleStatus(status),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                ],
                if (filter.isActive)
                  TextButton.icon(
                    onPressed: notifier.clear,
                    icon: const Icon(Icons.clear, size: 16),
                    label: const Text('Clear'),
                  ),
              ],
            ),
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
