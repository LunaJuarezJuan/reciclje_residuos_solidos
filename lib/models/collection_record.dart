import 'package:cloud_firestore/cloud_firestore.dart';

class CollectionRecord {
  final String id;
  final String routeId;
  final DateTime startTime;
  final DateTime? endTime;
  final List<CollectionPointRecord> pointRecords;
  final String collectorId;
  final String collectorName;
  final double totalDuration; // en minutos
  final bool isCompleted;
  final String? notes;

  CollectionRecord({
    required this.id,
    required this.routeId,
    required this.startTime,
    this.endTime,
    required this.pointRecords,
    required this.collectorId,
    required this.collectorName,
    this.totalDuration = 0.0,
    this.isCompleted = false,
    this.notes,
  });

  factory CollectionRecord.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CollectionRecord(
      id: doc.id,
      routeId: data['routeId'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: data['endTime'] != null 
          ? (data['endTime'] as Timestamp).toDate() 
          : null,
      pointRecords: (data['pointRecords'] as List<dynamic>?)
              ?.map((e) => CollectionPointRecord.fromMap(e))
              .toList() ??
          [],
      collectorId: data['collectorId'] ?? '',
      collectorName: data['collectorName'] ?? '',
      totalDuration: (data['totalDuration'] ?? 0.0).toDouble(),
      isCompleted: data['isCompleted'] ?? false,
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'routeId': routeId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'pointRecords': pointRecords.map((e) => e.toMap()).toList(),
      'collectorId': collectorId,
      'collectorName': collectorName,
      'totalDuration': totalDuration,
      'isCompleted': isCompleted,
      'notes': notes,
    };
  }
}

class CollectionPointRecord {
  final String pointId;
  final String pointName;
  final DateTime arrivalTime;
  final double weight; // Peso en kg
  final String wasteType;
  final String faculty;

  CollectionPointRecord({
    required this.pointId,
    required this.pointName,
    required this.arrivalTime,
    required this.weight,
    required this.wasteType,
    required this.faculty,
  });

  factory CollectionPointRecord.fromMap(Map<String, dynamic> data) {
    return CollectionPointRecord(
      pointId: data['pointId'] ?? '',
      pointName: data['pointName'] ?? '',
      arrivalTime: (data['arrivalTime'] as Timestamp).toDate(),
      weight: (data['weight'] ?? 0.0).toDouble(),
      wasteType: data['wasteType'] ?? '',
      faculty: data['faculty'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pointId': pointId,
      'pointName': pointName,
      'arrivalTime': Timestamp.fromDate(arrivalTime),
      'weight': weight,
      'wasteType': wasteType,
      'faculty': faculty,
    };
  }
}
