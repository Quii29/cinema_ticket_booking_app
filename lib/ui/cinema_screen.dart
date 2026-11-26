import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';
import 'filter_bar.dart';
import 'legend_panel.dart';
import 'seat_map_view.dart';
import 'selection_sheet.dart';

class CinemaScreen extends ConsumerWidget {
  const CinemaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF12141C),
      appBar: AppBar(
        title: const Text('Cinema Seat Map'),
        backgroundColor: const Color(0xFF1A1D28),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Reset View',
            onPressed: () {
              ref.read(viewControllerProvider).resetView();
            },
          ),
        ],
      ),
      body: isLandscape
          ? const Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      FilterBar(),
                      Expanded(
                        child: Stack(
                          children: [
                            SeatMapView(),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: LegendPanel(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SelectionSidePanel(),
              ],
            )
          : const Column(
              children: [
                FilterBar(),
                Expanded(
                  child: Stack(
                    children: [
                      SeatMapView(),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: LegendPanel(),
                      ),
                      SelectionSheet(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
