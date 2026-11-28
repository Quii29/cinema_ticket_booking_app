import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/filter_state.dart';
import '../models/seat.dart';
import '../painting/cinema_colors.dart';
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
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: VerticalDivider(width: 8, color: CinemaColors.borderStrong),
      ),
      for (final status in StatusFilter.values)
        _FilterPill(
          label: status.label,
          selected: filter.statuses.contains(status),
          onTap: () => notifier.toggleStatus(status),
        ),
      if (filter.isActive) ...[
        Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              '${matchingIds.length} match${matchingIds.length == 1 ? '' : 'es'}',
              style: const TextStyle(
                color: CinemaColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: notifier.clear,
          icon: const Icon(Icons.clear, size: 16, color: CinemaColors.errorText),
          label: const Text(
            'Clear',
            style: TextStyle(color: CinemaColors.errorText, fontSize: 12),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 32),
          ),
        ),
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 44,
          decoration: const BoxDecoration(
            color: CinemaColors.surfaceBar,
            border: Border(
              bottom: BorderSide(color: CinemaColors.border, width: 1),
            ),
          ),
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
            color: CinemaColors.errorSurface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'No seats match the current filter.',
                    style: TextStyle(color: CinemaColors.errorText, fontSize: 13),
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
      color: selected
          ? CinemaColors.amberAccent
          : CinemaColors.surfaceElevated,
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
                  ? CinemaColors.amberLight
                  : CinemaColors.borderStrong,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? CinemaColors.background
                  : CinemaColors.textPrimary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
