import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class LocalStorage {
  static const _bookingsKey = 'bookings_v1';
  static const _profileKey = 'profile_v1';

  Future<List<Booking>> loadBookings() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_bookingsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // corrupted data: start clean rather than crash
    }
  }

  Future<void> saveBookings(List<Booking> b) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_bookingsKey, jsonEncode(b.map((e) => e.toJson()).toList()));
  }

  Future<Profile> loadProfile() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_profileKey);
    if (raw == null) return const Profile();
    try {
      return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const Profile();
    }
  }

  Future<void> saveProfile(Profile pr) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_profileKey, jsonEncode(pr.toJson()));
  }
}
