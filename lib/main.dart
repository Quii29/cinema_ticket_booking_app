import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'painting/cinema_colors.dart';
import 'ui/cinema_screen.dart';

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
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: CinemaColors.background,
        colorScheme: const ColorScheme.dark(
          primary: CinemaColors.amberAccent,
          surface: CinemaColors.surface,
        ),
      ),
      home: const CinemaScreen(),
    );
  }
}
