import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/collection_record.dart';

class CollectionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'collection_records';

  // Crear registro de recolección
  Future<String> createCollectionRecord(CollectionRecord record) async {
    try {
      print('📝 Creando registro en Firestore...');
      print('   Colección: $collection');
      print('   isCompleted: ${record.isCompleted}');
      print('   pointRecords: ${record.pointRecords.length}');
      
      final data = record.toMap();
      print('   Datos a guardar: ${data.keys}');
      
      DocumentReference docRef = await _firestore
          .collection(collection)
          .add(data);
      
      print('✅ Registro creado con ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error al crear registro: $e');
      throw Exception('Error al crear registro de recolección: $e');
    }
  }

  // Obtener todos los registros
  Stream<List<CollectionRecord>> getCollectionRecords() {
    return _firestore
        .collection(collection)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CollectionRecord.fromFirestore(doc))
            .toList());
  }

  // Obtener registros por ruta
  Stream<List<CollectionRecord>> getCollectionRecordsByRoute(String routeId) {
    return _firestore
        .collection(collection)
        .where('routeId', isEqualTo: routeId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CollectionRecord.fromFirestore(doc))
            .toList());
  }

  // Actualizar registro
  Future<void> updateCollectionRecord(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(id).update(data);
    } catch (e) {
      throw Exception('Error al actualizar registro: $e');
    }
  }

  // Completar recolección
  Future<void> completeCollection(String id, DateTime endTime) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'endTime': Timestamp.fromDate(endTime),
        'isCompleted': true,
      });
    } catch (e) {
      throw Exception('Error al completar recolección: $e');
    }
  }

  // Obtener estadísticas por facultad
  Future<Map<String, double>> getStatisticsByFaculty(DateTime startDate, DateTime endDate) async {
    try {
      print('📊 Obteniendo estadísticas...');
      print('   Desde: $startDate');
      print('   Hasta: $endDate');
      
      QuerySnapshot snapshot = await _firestore
          .collection(collection)
          .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .where('isCompleted', isEqualTo: true)
          .get();

      print('   Documentos encontrados: ${snapshot.docs.length}');

      Map<String, double> stats = {};

      for (var doc in snapshot.docs) {
        CollectionRecord record = CollectionRecord.fromFirestore(doc);
        print('   Registro: ${doc.id}');
        print('     Puntos: ${record.pointRecords.length}');
        
        for (var pointRecord in record.pointRecords) {
          print('     - ${pointRecord.faculty}: ${pointRecord.weight} kg');
          stats[pointRecord.faculty] = (stats[pointRecord.faculty] ?? 0) + pointRecord.weight;
        }
      }

      print('   Estadísticas finales: $stats');
      return stats;
    } catch (e) {
      print('❌ Error al obtener estadísticas: $e');
      throw Exception('Error al obtener estadísticas: $e');
    }
  }
}
