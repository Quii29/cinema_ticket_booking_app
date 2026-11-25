import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    const ProviderScope(
      child: CinemaBookingApp(),
    ),
  );
}

class CinemaBookingApp extends StatelessWidget {
  const CinemaBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cinema Seat Map',
      theme: ThemeData.dark(useMaterial3: true),
      home: const _PlaceholderScreen(),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cinema Seat Map'),
      ),
      body: const Center(
        child: Text('Cinema Seat Map — Setup complete'),
      ),
    );
  }
}
