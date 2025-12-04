import 'package:cloud_firestore/cloud_firestore.dart';

class CollectionRoute {
  final String id;
  final String name;
  final List<String> recyclingPointIds; // IDs de puntos en orden
  final String description;
  final DateTime createdAt;
  final String createdBy;
  final bool isActive;
  final double estimatedDuration; // en minutos

  CollectionRoute({
    required this.id,
    required this.name,
    required this.recyclingPointIds,
    required this.description,
    required this.createdAt,
    required this.createdBy,
    this.isActive = true,
    this.estimatedDuration = 0.0,
  });

  factory CollectionRoute.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CollectionRoute(
      id: doc.id,
      name: data['name'] ?? '',
      recyclingPointIds: List<String>.from(data['recyclingPointIds'] ?? []),
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] ?? '',
      isActive: data['isActive'] ?? true,
      estimatedDuration: (data['estimatedDuration'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'recyclingPointIds': recyclingPointIds,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
      'isActive': isActive,
      'estimatedDuration': estimatedDuration,
    };
  }
}
