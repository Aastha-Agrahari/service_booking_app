import 'package:flutter/material.dart';
import 'data/api.dart';
import 'data/storage.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';

void main() {
  final state = AppState(api: MockServiceApi(), storage: LocalStorage())..init();
  runApp(BookingApp(state: state));
}

class BookingApp extends StatelessWidget {
  const BookingApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Service Booking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: HomeShell(state: state),
      );
}
