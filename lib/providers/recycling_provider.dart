import 'package:flutter/material.dart';
import '../models/recycling_point.dart';
import '../services/recycling_point_service.dart';

class RecyclingProvider with ChangeNotifier {
  final RecyclingPointService _service = RecyclingPointService();

  List<RecyclingPoint> _recyclingPoints = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RecyclingPoint> get recyclingPoints => _recyclingPoints;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Escuchar cambios en puntos de reciclaje
  void listenToRecyclingPoints() {
    _service.getRecyclingPoints().listen(
      (points) {
        _recyclingPoints = points;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Error al cargar puntos: $error';
        notifyListeners();
      },
    );
  }

  // Crear punto de reciclaje
  Future<bool> createRecyclingPoint({
    required String name,
    required String location,
    required double latitude,
    required double longitude,
    required String faculty,
    required String type,
    required String createdBy,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      RecyclingPoint point = RecyclingPoint(
        id: '',
        name: name,
        location: location,
        latitude: latitude,
        longitude: longitude,
        faculty: faculty,
        type: type,
        createdAt: DateTime.now(),
        createdBy: createdBy,
      );

      await _service.createRecyclingPoint(point);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Actualizar punto
  Future<bool> updateRecyclingPoint(String id, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.updateRecyclingPoint(id, data);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Eliminar punto
  Future<bool> deleteRecyclingPoint(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.deleteRecyclingPoint(id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener punto por ID
  Future<RecyclingPoint?> getRecyclingPointById(String id) async {
    return await _service.getRecyclingPointById(id);
  }
}
