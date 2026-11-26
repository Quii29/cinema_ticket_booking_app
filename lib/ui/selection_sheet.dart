import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

class SelectionSheet extends ConsumerWidget {
  const SelectionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSeats = ref.watch(selectedSeatsProvider);
    final totalPrice = ref.watch(totalPriceProvider);
    final layout = ref.watch(seatLayoutProvider);
    final viewController = ref.watch(viewControllerProvider);

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final initialSize = isLandscape ? 0.18 : 0.13;
    final minSize = isLandscape ? 0.16 : 0.12;
    final maxSize = isLandscape ? 0.42 : 0.48;
    final snapSizes = isLandscape ? const [0.18, 0.42] : const [0.13, 0.45];

    final count = selectedSeats.length;
    final countLabel = count == 1 ? '1 seat selected' : '$count seats selected';

    return DraggableScrollableSheet(
      initialChildSize: initialSize,
      minChildSize: minSize,
      maxChildSize: maxSize,
      snap: true,
      snapSizes: snapSizes,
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
            child: ListView(
              controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF475569),
                    borderRadius: BorderRadius.circular(2),
                  ),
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
                    formatVnd(totalPrice),
                    style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFF2D3348)),
              if (selectedSeats.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Tap an available seat on the map to select it.',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                    ),
                  ),
                )
              else
                for (final seat in selectedSeats)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: const Color(0xFF12141C),
                      radius: 18,
                      child: Text(
                        seat.id,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      'Row ${seat.row}, Seat ${seat.number}',
                      style: const TextStyle(
                        color: Color(0xFFF1F5F9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${seat.type.label} • ${formatVnd(seat.price)}',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Color(0xFF94A3B8),
                      ),
                      tooltip: 'Remove ${seat.id}',
                      onPressed: () {
                        ref
                            .read(selectedSeatIdsProvider.notifier)
                            .remove(seat.id);
                      },
                    ),
                    onTap: () {
                      final geom = layout.byId[seat.id];
                      if (geom != null) {
                        viewController.focusOn(geom.rect, seatId: seat.id);
                      }
                    },
                  ),
            ],
          ),
          ),
        );
      },
    );
  }
}
