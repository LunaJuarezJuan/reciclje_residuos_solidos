import 'package:flutter/material.dart';
import '../services/collection_service.dart';

class StatisticsProvider with ChangeNotifier {
  final CollectionService _service = CollectionService();

  Map<String, double> _facultyStats = {};
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, double> get facultyStats => _facultyStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Cargar estadísticas por facultad
  Future<void> loadFacultyStatistics(DateTime startDate, DateTime endDate) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _facultyStats = await _service.getStatisticsByFaculty(startDate, endDate);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Obtener porcentaje de cada facultad
  Map<String, double> getFacultyPercentages() {
    if (_facultyStats.isEmpty) return {};

    double total = _facultyStats.values.reduce((a, b) => a + b);
    if (total == 0) return {};

    return _facultyStats.map((key, value) => MapEntry(key, (value / total) * 100));
  }

  // Obtener facultad con mayor recolección
  String? getTopFaculty() {
    if (_facultyStats.isEmpty) return null;

    return _facultyStats.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }
}
