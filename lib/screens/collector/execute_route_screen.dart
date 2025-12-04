import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/recycling_provider.dart';
import '../../models/collection_route.dart';
import '../../models/collection_record.dart';
import '../../models/recycling_point.dart';
import '../../services/collection_service.dart';
import '../../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

class ExecuteRouteScreen extends StatefulWidget {
  final CollectionRoute route;

  const ExecuteRouteScreen({super.key, required this.route});

  @override
  State<ExecuteRouteScreen> createState() => _ExecuteRouteScreenState();
}

class _ExecuteRouteScreenState extends State<ExecuteRouteScreen> {
  final CollectionService _collectionService = CollectionService();
  final LocationService _locationService = LocationService();
  
  GoogleMapController? _mapController;
  Position? _currentPosition;
  Set<Marker> _markers = {};
  
  DateTime? _startTime;
  DateTime? _endTime;
  bool _isCollecting = false;
  int _currentPointIndex = 0;
  
  final Map<String, double> _pointWeights = {};
  final Map<String, String> _pointNotes = {};
  
  List<RecyclingPoint> _routePoints = [];

  @override
  void initState() {
    super.initState();
    _initializeRoute();
  }

  Future<void> _initializeRoute() async {
    final recyclingProvider = context.read<RecyclingProvider>();
    
    // Cargar puntos de la ruta
    setState(() {
      _routePoints = widget.route.recyclingPointIds
          .map((id) => recyclingProvider.recyclingPoints.firstWhere(
                (p) => p.id == id,
                orElse: () => RecyclingPoint(
                  id: id,
                  name: 'Punto no encontrado',
                  location: '',
                  latitude: 0,
                  longitude: 0,
                  faculty: '',
                  type: '',
                  createdAt: DateTime.now(),
                  createdBy: '',
                ),
              ))
          .toList();
    });

    // Obtener ubicación actual
    try {
      final position = await _locationService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
      });
      _updateMarkers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener ubicación: $e')),
        );
      }
    }
  }

  void _updateMarkers() {
    if (_currentPosition == null) return;

    setState(() {
      _markers.clear();

      // Marcador de ubicación actual
      _markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Mi ubicación'),
        ),
      );

      // Marcadores de puntos de la ruta
      for (int i = 0; i < _routePoints.length; i++) {
        final point = _routePoints[i];
        final isCompleted = _pointWeights.containsKey(point.id);
        final isCurrent = i == _currentPointIndex && _isCollecting;

        _markers.add(
          Marker(
            markerId: MarkerId(point.id),
            position: LatLng(point.latitude, point.longitude),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              isCompleted
                  ? BitmapDescriptor.hueGreen
                  : isCurrent
                      ? BitmapDescriptor.hueOrange
                      : BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: '${i + 1}. ${point.name}',
              snippet: point.location,
            ),
          ),
        );
      }
    });
  }

  void _startCollection() {
    setState(() {
      _startTime = DateTime.now();
      _isCollecting = true;
      _currentPointIndex = 0;
    });
    _updateMarkers();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recolección iniciada. Dirígete al primer punto.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showPointDialog(RecyclingPoint point, int index) {
    final weightController = TextEditingController(
      text: _pointWeights[point.id]?.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: _pointNotes[point.id] ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Punto ${index + 1}: ${point.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: weightController,
              decoration: const InputDecoration(
                labelText: 'Peso recolectado (kg)',
                border: OutlineInputBorder(),
                suffixText: 'kg',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final weight = double.tryParse(weightController.text);
              if (weight == null || weight <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un peso válido')),
                );
                return;
              }

              setState(() {
                _pointWeights[point.id] = weight;
                _pointNotes[point.id] = notesController.text;
                if (_currentPointIndex < _routePoints.length - 1) {
                  _currentPointIndex++;
                }
              });
              _updateMarkers();

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Punto completado. ${_pointWeights.length}/${_routePoints.length}',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _finishCollection() async {
    if (_pointWeights.length < _routePoints.length) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar finalización'),
          content: Text(
            'Has completado ${_pointWeights.length} de ${_routePoints.length} puntos. ¿Deseas finalizar de todos modos?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Finalizar'),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    setState(() {
      _endTime = DateTime.now();
      _isCollecting = false;
    });

    await _saveCollection();
  }

  Future<void> _saveCollection() async {
    if (_startTime == null || _endTime == null) return;

    final authProvider = context.read<AuthProvider>();
    final duration = _endTime!.difference(_startTime!).inMinutes.toDouble();

    // Crear registros por punto
    final pointRecords = <CollectionPointRecord>[];
    for (var entry in _pointWeights.entries) {
      final pointId = entry.key;
      final weight = entry.value;
      final point = _routePoints.firstWhere((p) => p.id == pointId);

      pointRecords.add(CollectionPointRecord(
        pointId: pointId,
        pointName: point.name,
        arrivalTime: DateTime.now(),
        weight: weight,
        wasteType: point.type,
        faculty: point.faculty,
      ));
    }

    // Crear registro completo
    final record = CollectionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      routeId: widget.route.id,
      startTime: _startTime!,
      endTime: _endTime,
      pointRecords: pointRecords,
      collectorId: authProvider.user!.uid,
      collectorName: authProvider.userModel?.name ?? '',
      totalDuration: duration,
      isCompleted: true,
      notes: _pointNotes.values.join('; '),
    );

    try {
      await _collectionService.createCollectionRecord(record);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recolección guardada exitosamente'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Volver al dashboard
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalWeight = _pointWeights.values.fold(0.0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.route.name),
        actions: [
          if (_isCollecting)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _finishCollection,
              tooltip: 'Finalizar recolección',
            ),
        ],
      ),
      body: Column(
        children: [
          // Mapa
          Expanded(
            flex: 2,
            child: _currentPosition == null
                ? const Center(child: CircularProgressIndicator())
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      zoom: 15,
                    ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                  ),
          ),

          // Panel de información
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Estado
                  if (!_isCollecting)
                    ElevatedButton.icon(
                      onPressed: _startCollection,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Iniciar Recolección'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    )
                  else
                    Card(
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.directions_walk, color: Colors.green),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Recolección en curso',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${_pointWeights.length}/${_routePoints.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: _routePoints.isEmpty
                                  ? 0
                                  : _pointWeights.length / _routePoints.length,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation(Colors.green),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total: ${totalWeight.toStringAsFixed(1)} kg',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (_startTime != null)
                                  Text(
                                    'Tiempo: ${DateTime.now().difference(_startTime!).inMinutes} min',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Lista de puntos
                  Text(
                    'Puntos de Recolección',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ..._routePoints.asMap().entries.map((entry) {
                    final index = entry.key;
                    final point = entry.value;
                    final isCompleted = _pointWeights.containsKey(point.id);
                    final isCurrent = index == _currentPointIndex && _isCollecting;

                    return Card(
                      color: isCompleted
                          ? Colors.green.shade50
                          : isCurrent
                              ? Colors.orange.shade50
                              : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCompleted
                              ? Colors.green
                              : isCurrent
                                  ? Colors.orange
                                  : Colors.grey,
                          child: isCompleted
                              ? const Icon(Icons.check, color: Colors.white)
                              : Text(
                                  '${index + 1}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                        ),
                        title: Text(point.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(point.location),
                            if (isCompleted)
                              Text(
                                '${_pointWeights[point.id]} kg',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                          ],
                        ),
                        trailing: _isCollecting
                            ? IconButton(
                                icon: Icon(
                                  isCompleted ? Icons.edit : Icons.add_circle,
                                  color: isCompleted ? Colors.orange : Colors.green,
                                ),
                                onPressed: () => _showPointDialog(point, index),
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
