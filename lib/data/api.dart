import '../models/models.dart';

/// REST-style API abstraction. The default implementation is a simulated
/// backend (latency + optional failure) so the app is fully runnable offline;
/// swap in an http-based implementation without touching UI/state code.
abstract class ServiceApi {
  Future<List<Service>> fetchServices();
}

class MockServiceApi implements ServiceApi {
  MockServiceApi({this.latency = const Duration(milliseconds: 600), this.failNext = false});
  final Duration latency;
  bool failNext;

  static const _json = <Map<String, dynamic>>[
    {'id': 's1', 'name': 'Haircut & Styling', 'category': 'Salon', 'description': 'Cut, wash and style with a senior stylist.', 'durationMinutes': 45, 'price': 25.0},
    {'id': 's2', 'name': 'Deep Tissue Massage', 'category': 'Wellness', 'description': 'Relieve muscle tension and stress.', 'durationMinutes': 60, 'price': 55.0},
    {'id': 's3', 'name': 'Home Cleaning', 'category': 'Home', 'description': 'Full apartment clean by a vetted team.', 'durationMinutes': 120, 'price': 80.0},
    {'id': 's4', 'name': 'AC Servicing', 'category': 'Home', 'description': 'Filter clean, gas check and inspection.', 'durationMinutes': 60, 'price': 40.0},
    {'id': 's5', 'name': 'Personal Training', 'category': 'Wellness', 'description': 'One-to-one coached workout session.', 'durationMinutes': 50, 'price': 30.0},
    {'id': 's6', 'name': 'Manicure', 'category': 'Salon', 'description': 'Nail shaping, care and polish.', 'durationMinutes': 30, 'price': 18.0},
  ];

  @override
  Future<List<Service>> fetchServices() async {
    await Future<void>.delayed(latency);
    if (failNext) {
      failNext = false;
      throw Exception('Network unavailable');
    }
    return _json.map(Service.fromJson).toList();
  }
}
