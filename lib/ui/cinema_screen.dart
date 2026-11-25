import 'package:material_ui/material_ui.dart';

import '../data/mock_seat_data.dart';
import '../logic/seat_layout.dart';
import '../painting/cinema_painter.dart';

class CinemaScreen extends StatefulWidget {
  const CinemaScreen({super.key});

  @override
  State<CinemaScreen> createState() => _CinemaScreenState();
}

class _CinemaScreenState extends State<CinemaScreen> {
  late final SeatLayout _layout;
  late final CinemaPainter _painter;

  @override
  void initState() {
    super.initState();
    final seats = generateMockSeats();
    _layout = SeatLayout.compute(seats);
    _painter = CinemaPainter(layout: _layout);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12141C),
      appBar: AppBar(
        title: const Text('Cinema Seat Map'),
        backgroundColor: const Color(0xFF1A1D28),
      ),
      body: CustomPaint(
        painter: _painter,
        size: Size.infinite,
      ),
    );
  }
}
