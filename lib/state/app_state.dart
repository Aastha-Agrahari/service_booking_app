import 'package:flutter/foundation.dart';
import '../data/api.dart';
import '../data/storage.dart';
import '../models/models.dart';

enum LoadStatus { loading, ready, error }

class BookingException implements Exception {
  final String message;
  BookingException(this.message);
  @override
  String toString() => message;
}

class AppState extends ChangeNotifier {
  AppState({required this.api, required this.storage, DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final ServiceApi api;
  final LocalStorage storage;
  final DateTime Function() _now;

  LoadStatus status = LoadStatus.loading;
  String? error;
  List<Service> services = [];
  List<Booking> bookings = [];
  Profile profile = const Profile();

  /// Business hours: 09:00-17:00, 30-minute grid.
  static const openHour = 9, closeHour = 17;

  Future<void> init() async {
    bookings = await storage.loadBookings();
    profile = await storage.loadProfile();
    await loadServices();
  }

  Future<void> loadServices() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      services = await api.fetchServices();
      status = LoadStatus.ready;
    } catch (e) {
      error = 'Could not load services. Check your connection and retry.';
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// All slots for [day] that fit the service duration before closing.
  List<DateTime> slotsFor(Service s, DateTime day) {
    final slots = <DateTime>[];
    final close = DateTime(day.year, day.month, day.day, closeHour);
    var t = DateTime(day.year, day.month, day.day, openHour);
    while (!t.add(Duration(minutes: s.durationMinutes)).isAfter(close)) {
      slots.add(t);
      t = t.add(const Duration(minutes: 30));
    }
    return slots;
  }

  bool isSlotAvailable(Service s, DateTime start) {
    if (!start.isAfter(_now())) return false; // past
    final end = start.add(Duration(minutes: s.durationMinutes));
    for (final b in bookings.where((b) => !b.cancelled)) {
      final other = services.where((x) => x.id == b.serviceId);
      final dur = other.isEmpty ? 60 : other.first.durationMinutes;
      final bEnd = b.start.add(Duration(minutes: dur));
      if (start.isBefore(bEnd) && b.start.isBefore(end)) return false; // overlap
    }
    return true;
  }

  Future<Booking> book(Service s, DateTime start) async {
    if (!profile.isComplete) {
      throw BookingException('Please complete your profile (name and email) first.');
    }
    if (!isSlotAvailable(s, start)) {
      throw BookingException('That slot is no longer available. Pick another time.');
    }
    final b = Booking(
      id: 'BK${_now().microsecondsSinceEpoch}',
      serviceId: s.id,
      serviceName: s.name,
      start: start,
    );
    bookings = [...bookings, b];
    await storage.saveBookings(bookings);
    notifyListeners();
    return b;
  }

  Future<void> cancel(String id) async {
    bookings = [for (final b in bookings) b.id == id ? b.copyWith(cancelled: true) : b];
    await storage.saveBookings(bookings);
    notifyListeners();
  }

  Future<void> updateProfile(Profile p) async {
    profile = p;
    await storage.saveProfile(p);
    notifyListeners();
  }

  static String? validateName(String? v) =>
      (v == null || v.trim().length < 2) ? 'Enter your full name' : null;
  static String? validateEmail(String? v) =>
      (v != null && RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()))
          ? null
          : 'Enter a valid email';
  static String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    return RegExp(r'^\+?[0-9 ]{7,15}$').hasMatch(v.trim()) ? null : 'Enter a valid phone number';
  }
}
