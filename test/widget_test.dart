
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:service_booking_app/main.dart';
import 'package:service_booking_app/data/api.dart';
import 'package:service_booking_app/data/storage.dart';
import 'package:service_booking_app/state/app_state.dart';

void main() {
  testWidgets('Service Booking app smoke test',
      (WidgetTester tester) async {

    // Initialize application state
    final state = AppState(
      api: MockServiceApi(),
      storage: LocalStorage(),
    )..init();

    // Launch the application
    await tester.pumpWidget(
      BookingApp(state: state),
    );

    await tester.pumpAndSettle();

    // Verify that the application launches successfully
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
