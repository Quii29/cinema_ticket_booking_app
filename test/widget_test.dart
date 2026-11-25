import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_ticket_booking/main.dart';

void main() {
  testWidgets('Placeholder screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CinemaBookingApp(),
      ),
    );

    expect(find.text('Cinema Seat Map'), findsOneWidget);
    expect(find.text('Cinema Seat Map — Setup complete'), findsOneWidget);
  });
}
