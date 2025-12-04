import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/collection_route.dart';

class RouteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'collection_routes';

  // Crear ruta
  Future<String> createRoute(CollectionRoute route) async {
    try {
      DocumentReference docRef = await _firestore
          .collection(collection)
          .add(route.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear ruta: $e');
    }
  }

  // Obtener todas las rutas
  Stream<List<CollectionRoute>> getRoutes() {
    return _firestore
        .collection(collection)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CollectionRoute.fromFirestore(doc))
            .toList());
  }

  // Obtener ruta por ID
  Future<CollectionRoute?> getRouteById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return CollectionRoute.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener ruta: $e');
    }
  }

  // Actualizar ruta
  Future<void> updateRoute(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collection).doc(id).update(data);
    } catch (e) {
      throw Exception('Error al actualizar ruta: $e');
    }
  }

  // Eliminar ruta (lógico)
  Future<void> deleteRoute(String id) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Error al eliminar ruta: $e');
    }
  }
}
