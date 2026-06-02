import 'package:cloud_firestore/cloud_firestore.dart';

class ShopperProfile {
  const ShopperProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.location,
    required this.phoneNumber,
    required this.role,
    required this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final String location;
  final String phoneNumber;
  final String role;
  final DateTime? updatedAt;

  factory ShopperProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};

    return ShopperProfile(
      uid: doc.id,
      displayName:
          _stringValue(data['displayName'], fallback: 'Marketplace user'),
      email: _stringValue(data['email']),
      location: _stringValue(data['location'], fallback: 'Ghana'),
      phoneNumber: _stringValue(data['phoneNumber']),
      role: _stringValue(data['role'], fallback: 'customer'),
      updatedAt: _dateTimeValue(data['updatedAt']),
    );
  }

  ShopperProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? location,
    String? phoneNumber,
    String? role,
    DateTime? updatedAt,
  }) {
    return ShopperProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      location: location ?? this.location,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static String _stringValue(
    Object? value, {
    String fallback = '',
  }) {
    final text = '$value'.trim();
    return text.isEmpty || text == 'null' ? fallback : text;
  }

  static DateTime? _dateTimeValue(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
