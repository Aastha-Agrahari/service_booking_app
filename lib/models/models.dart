class Service {
  final String id;
  final String name;
  final String category;
  final String description;
  final int durationMinutes;
  final double price;
  const Service({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.durationMinutes,
    required this.price,
  });

  factory Service.fromJson(Map<String, dynamic> j) => Service(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        description: j['description'] as String,
        durationMinutes: j['durationMinutes'] as int,
        price: (j['price'] as num).toDouble(),
      );
}

class Booking {
  final String id;
  final String serviceId;
  final String serviceName;
  final DateTime start;
  final bool cancelled;
  const Booking({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.start,
    this.cancelled = false,
  });

  Booking copyWith({bool? cancelled}) => Booking(
        id: id,
        serviceId: serviceId,
        serviceName: serviceName,
        start: start,
        cancelled: cancelled ?? this.cancelled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'start': start.toIso8601String(),
        'cancelled': cancelled,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        serviceId: j['serviceId'] as String,
        serviceName: j['serviceName'] as String,
        start: DateTime.parse(j['start'] as String),
        cancelled: j['cancelled'] as bool? ?? false,
      );
}

class Profile {
  final String name;
  final String email;
  final String phone;
  const Profile({this.name = '', this.email = '', this.phone = ''});

  bool get isComplete => name.isNotEmpty && email.isNotEmpty;

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'phone': phone};
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
      );
}
