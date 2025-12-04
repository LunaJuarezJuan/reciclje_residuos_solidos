import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recycling_point.dart';

class RecyclingPointService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'recycling_points';

  // Crear punto de reciclaje
  Future<String> createRecyclingPoint(RecyclingPoint point) async {
    try {
      DocumentReference docRef = await _firestore
          .collection(collection)
          .add(point.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear punto de reciclaje: $e');
    }
  }

  // Obtener todos los puntos de reciclaje
  Stream<List<RecyclingPoint>> getRecyclingPoints() {
    return _firestore
        .collection(collection)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RecyclingPoint.fromFirestore(doc))
            .toList());
  }

  // Obtener puntos por facultad
  Stream<List<RecyclingPoint>> getRecyclingPointsByFaculty(String faculty) {
    return _firestore
        .collection(collection)
        .where('faculty', isEqualTo: faculty)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RecyclingPoint.fromFirestore(doc))
            .toList());
  }

  // Actualizar punto de reciclaje
  Future<void> updateRecyclingPoint(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(id).update(data);
    } catch (e) {
      throw Exception('Error al actualizar punto de reciclaje: $e');
    }
  }

  // Eliminar punto de reciclaje (lógico)
  Future<void> deleteRecyclingPoint(String id) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Error al eliminar punto de reciclaje: $e');
    }
  }

  // Obtener punto por ID
  Future<RecyclingPoint?> getRecyclingPointById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return RecyclingPoint.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener punto de reciclaje: $e');
    }
  }
}
