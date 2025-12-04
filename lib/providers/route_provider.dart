import 'package:flutter/material.dart';
import '../models/collection_route.dart';
import '../services/route_service.dart';

class RouteProvider with ChangeNotifier {
  final RouteService _service = RouteService();

  List<CollectionRoute> _routes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CollectionRoute> get routes => _routes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Escuchar cambios en rutas
  void listenToRoutes() {
    _service.getRoutes().listen(
      (routes) {
        _routes = routes;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Error al cargar rutas: $error';
        notifyListeners();
      },
    );
  }

  // Crear ruta
  Future<bool> createRoute({
    required String name,
    required List<String> recyclingPointIds,
    required String description,
    required String createdBy,
    required double estimatedDuration,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      CollectionRoute route = CollectionRoute(
        id: '',
        name: name,
        recyclingPointIds: recyclingPointIds,
        description: description,
        createdAt: DateTime.now(),
        createdBy: createdBy,
        estimatedDuration: estimatedDuration,
      );

      await _service.createRoute(route);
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

  // Actualizar ruta
  Future<bool> updateRoute(String id, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.updateRoute(id, data);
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

  // Eliminar ruta
  Future<bool> deleteRoute(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.deleteRoute(id);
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

  // Obtener ruta por ID
  Future<CollectionRoute?> getRouteById(String id) async {
    return await _service.getRouteById(id);
  }
}
