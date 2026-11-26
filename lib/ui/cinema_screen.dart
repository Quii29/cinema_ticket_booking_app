import 'package:material_ui/material_ui.dart';

import 'seat_map_view.dart';
import 'selection_sheet.dart';

class CinemaScreen extends StatelessWidget {
  const CinemaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12141C),
      appBar: AppBar(
        title: const Text('Cinema Seat Map'),
        backgroundColor: const Color(0xFF1A1D28),
      ),
      body: const Stack(
        children: [
          SeatMapView(),
          SelectionSheet(),
        ],
      ),
    );
  }
}
