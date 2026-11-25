import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cinema_ticket_booking/main.dart';

void main() {
  testWidgets('CinemaScreen renders with CustomPaint', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CinemaBookingApp(),
      ),
    );

    expect(find.text('Cinema Seat Map'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
