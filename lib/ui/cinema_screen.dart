import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../painting/cinema_colors.dart';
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
      backgroundColor: CinemaColors.background,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.theaters, color: CinemaColors.amberAccent, size: 22),
            SizedBox(width: 8),
            Text(
              'Cinema Seat Map',
              style: TextStyle(
                color: CinemaColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        backgroundColor: CinemaColors.surface,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: CinemaColors.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.center_focus_strong,
              color: CinemaColors.textPrimary,
            ),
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
                              left: 12,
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
                        left: 12,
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
