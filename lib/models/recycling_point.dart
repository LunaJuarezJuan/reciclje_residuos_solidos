import 'package:cloud_firestore/cloud_firestore.dart';

class RecyclingPoint {
  final String id;
  final String name;
  final String location; // Ubicación descriptiva
  final double latitude;
  final double longitude;
  final String faculty; // Facultad o escuela
  final String type; // Tipo de tacho (orgánico, inorgánico, reciclable)
  final DateTime createdAt;
  final String createdBy;
  final bool isActive;

  RecyclingPoint({
    required this.id,
    required this.name,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.faculty,
    required this.type,
    required this.createdAt,
    required this.createdBy,
    this.isActive = true,
  });

  factory RecyclingPoint.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return RecyclingPoint(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      faculty: data['faculty'] ?? '',
      type: data['type'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] ?? '',
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'faculty': faculty,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
      'isActive': isActive,
    };
  }
}
