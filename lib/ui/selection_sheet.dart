import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../state/providers.dart';

/// Formats an integer VND amount with dot thousands separators, e.g. `80.000 đ`.
String formatVnd(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return '${buffer.toString()} đ';
}

/// Portrait expandable bottom sheet for selected seats.
class SelectionSheet extends ConsumerWidget {
  const SelectionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSeats = ref.watch(selectedSeatsProvider);
    final totalPrice = ref.watch(totalPriceProvider);

    final count = selectedSeats.length;
    final countLabel = count == 1 ? '1 seat selected' : '$count seats selected';

    return DraggableScrollableSheet(
      initialChildSize: 0.14,
      minChildSize: 0.11,
      maxChildSize: 0.50,
      snap: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1D28),
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            border: Border(
              top: BorderSide(color: Color(0xFF2D3348), width: 1),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SheetHeaderDelegate(
                    countLabel: countLabel,
                    totalText: formatVnd(totalPrice),
                  ),
                ),
                if (selectedSeats.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: Center(
                        child: Text(
                          'Tap an available seat on the map to select it.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _SeatListItem(seat: selectedSeats[index]),
                        childCount: selectedSeats.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SheetHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _SheetHeaderDelegate({
    required this.countLabel,
    required this.totalText,
  });

  final String countLabel;
  final String totalText;

  @override
  double get minExtent => 64;

  @override
  double get maxExtent => 64;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: 64,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D28),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(
          bottom: BorderSide(color: Color(0xFF2D3348), width: 1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF475569),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                countLabel,
                style: const TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                totalText,
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SheetHeaderDelegate oldDelegate) {
    return oldDelegate.countLabel != countLabel ||
        oldDelegate.totalText != totalText;
  }
}

/// Collapsible right-hand side panel for landscape mode.
class SelectionSidePanel extends ConsumerStatefulWidget {
  const SelectionSidePanel({super.key});

  @override
  ConsumerState<SelectionSidePanel> createState() => _SelectionSidePanelState();
}

class _SelectionSidePanelState extends ConsumerState<SelectionSidePanel> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final selectedSeats = ref.watch(selectedSeatsProvider);
    final totalPrice = ref.watch(totalPriceProvider);
    final count = selectedSeats.length;

    if (!_expanded) {
      return Container(
        width: 56,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1D28),
          border: Border(
            left: BorderSide(color: Color(0xFF2D3348), width: 1),
          ),
        ),
        child: Column(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Color(0xFFF1F5F9)),
              tooltip: 'Expand tickets',
              onPressed: () => setState(() => _expanded = true),
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: const Color(0xFF12141C),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final countLabel = count == 1 ? '1 seat selected' : '$count seats selected';

    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1D28),
        border: Border(
          left: BorderSide(color: Color(0xFF2D3348), width: 1),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          countLabel,
                          style: const TextStyle(
                            color: Color(0xFFF1F5F9),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          formatVnd(totalPrice),
                          style: const TextStyle(
                            color: Color(0xFFF59E0B),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF94A3B8),
                    ),
                    tooltip: 'Collapse tickets',
                    onPressed: () => setState(() => _expanded = false),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFF2D3348)),
            Expanded(
              child: selectedSeats.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Tap an available seat on the map to select it.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      itemCount: selectedSeats.length,
                      itemBuilder: (context, index) =>
                          _SeatListItem(seat: selectedSeats[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatListItem extends ConsumerStatefulWidget {
  const _SeatListItem({required this.seat});

  final Seat seat;

  @override
  ConsumerState<_SeatListItem> createState() => _SeatListItemState();
}

class _SeatListItemState extends ConsumerState<_SeatListItem> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final seat = widget.seat;
    final layout = ref.watch(seatLayoutProvider);
    final viewController = ref.watch(viewControllerProvider);

    return InkWell(
      onTap: () {
        final geom = layout.byId[seat.id];
        if (geom != null) {
          viewController.focusOn(geom.rect, seatId: seat.id);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: const Color(0xFF12141C),
                  radius: 15,
                  child: Text(
                    seat.id,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${seat.id} • ${formatVnd(seat.price)}',
                    style: const TextStyle(
                      color: Color(0xFFF1F5F9),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _showDetails
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF94A3B8),
                    size: 20,
                  ),
                  tooltip: _showDetails ? 'Hide details' : 'View details',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() => _showDetails = !_showDetails);
                  },
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF94A3B8),
                    size: 18,
                  ),
                  tooltip: 'Remove ${seat.id}',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    ref.read(selectedSeatIdsProvider.notifier).remove(seat.id);
                  },
                ),
              ],
            ),
            ClipRect(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: double.infinity,
                  child: _showDetails
                      ? Padding(
                          padding: const EdgeInsets.only(
                            left: 40,
                            top: 2,
                            bottom: 4,
                          ),
                          child: Text(
                            'Row ${seat.row}, Seat ${seat.number} • ${seat.type.label}',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
