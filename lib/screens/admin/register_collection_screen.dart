import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/route_provider.dart';
import '../../providers/recycling_provider.dart';
import '../../models/collection_route.dart';
import '../../models/recycling_point.dart';
import '../../models/collection_record.dart';
import '../../services/collection_service.dart';

class RegisterCollectionScreen extends StatefulWidget {
  const RegisterCollectionScreen({super.key});

  @override
  State<RegisterCollectionScreen> createState() => _RegisterCollectionScreenState();
}

class _RegisterCollectionScreenState extends State<RegisterCollectionScreen> {
  final CollectionService _collectionService = CollectionService();
  final _formKey = GlobalKey<FormState>();
  
  CollectionRoute? _selectedRoute;
  final Map<String, double> _pointWeights = {};
  final Map<String, String> _pointObservations = {};
  DateTime? _startTime;
  DateTime? _endTime;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RouteProvider>().listenToRoutes();
      context.read<RecyclingProvider>().listenToRecyclingPoints();
    });
  }

  void _startCollection() {
    if (_selectedRoute == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una ruta primero')),
      );
      return;
    }

    setState(() {
      _startTime = DateTime.now();
      _isRecording = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recolección iniciada. Registra el peso en cada punto.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _endCollection() {
    setState(() {
      _endTime = DateTime.now();
      _isRecording = false;
    });
  }

  Future<void> _saveCollection() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRoute == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los datos de la recolección')),
      );
      return;
    }

    if (_pointWeights.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registra al menos un peso')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final recyclingProvider = context.read<RecyclingProvider>();
    final totalDuration = _endTime!.difference(_startTime!).inMinutes.toDouble();

    // Crear los registros por punto
    final pointRecords = <CollectionPointRecord>[];
    for (var entry in _pointWeights.entries) {
      final pointId = entry.key;
      final weight = entry.value;
      final point = recyclingProvider.recyclingPoints
          .firstWhere((p) => p.id == pointId);
      
      pointRecords.add(CollectionPointRecord(
        pointId: pointId,
        pointName: point.name,
        arrivalTime: DateTime.now(),
        weight: weight,
        wasteType: point.type,
        faculty: point.faculty,
      ));
    }

    // Crear el registro completo
    final record = CollectionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      routeId: _selectedRoute!.id,
      startTime: _startTime!,
      endTime: _endTime,
      pointRecords: pointRecords,
      collectorId: authProvider.user!.uid,
      collectorName: authProvider.userModel?.name ?? '',
      totalDuration: totalDuration,
      isCompleted: true,
      notes: _pointObservations.values.join('; '),
    );

    try {
      await _collectionService.createCollectionRecord(record);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recolección registrada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al registrar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Recolección'),
        actions: [
          if (_isRecording)
            IconButton(
              icon: const Icon(Icons.stop),
              onPressed: _endCollection,
              tooltip: 'Finalizar recolección',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Selección de ruta
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seleccionar Ruta',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Consumer<RouteProvider>(
                      builder: (context, provider, _) {
                        final routes = provider.routes.where((r) => r.isActive).toList();
                        
                        if (routes.isEmpty) {
                          return const Text('No hay rutas activas disponibles');
                        }

                        return DropdownButtonFormField<CollectionRoute>(
                          value: _selectedRoute,
                          decoration: const InputDecoration(
                            labelText: 'Ruta *',
                            border: OutlineInputBorder(),
                          ),
                          items: routes.map((route) {
                            return DropdownMenuItem(
                              value: route,
                              child: Text(route.name),
                            );
                          }).toList(),
                          onChanged: _isRecording ? null : (value) {
                            setState(() => _selectedRoute = value);
                          },
                          validator: (value) {
                            if (value == null) return 'Selecciona una ruta';
                            return null;
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tiempos
            Card(
              color: _isRecording ? Colors.green.shade50 : null,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Control de Tiempo',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (_isRecording)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'EN CURSO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_startTime != null)
                      _TimeRow(
                        label: 'Inicio',
                        time: _startTime!,
                      ),
                    if (_endTime != null) ...[
                      const SizedBox(height: 8),
                      _TimeRow(
                        label: 'Fin',
                        time: _endTime!,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Duración total: ${_endTime!.difference(_startTime!).inMinutes} minutos',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (!_isRecording && _selectedRoute != null)
                      ElevatedButton.icon(
                        onPressed: _startCollection,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Iniciar Recolección'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Registro de pesos por punto
            if (_selectedRoute != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Registro de Residuos por Punto',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Consumer<RecyclingProvider>(
                        builder: (context, provider, _) {
                          final points = provider.recyclingPoints
                              .where((p) => _selectedRoute!.recyclingPointIds.contains(p.id))
                              .toList();

                          if (points.isEmpty) {
                            return const Text('No se encontraron puntos en esta ruta');
                          }

                          return Column(
                            children: points.map((point) {
                              return _PointWeightCard(
                                point: point,
                                enabled: _isRecording,
                                initialWeight: _pointWeights[point.id],
                                initialObservation: _pointObservations[point.id],
                                onWeightChanged: (weight) {
                                  setState(() {
                                    if (weight > 0) {
                                      _pointWeights[point.id] = weight;
                                    } else {
                                      _pointWeights.remove(point.id);
                                    }
                                  });
                                },
                                onObservationChanged: (obs) {
                                  setState(() {
                                    if (obs.isNotEmpty) {
                                      _pointObservations[point.id] = obs;
                                    } else {
                                      _pointObservations.remove(point.id);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),
                      if (_pointWeights.isNotEmpty) ...[
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Recolectado:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_pointWeights.values.fold(0.0, (a, b) => a + b).toStringAsFixed(2)} kg',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botón guardar
              ElevatedButton(
                onPressed: (_endTime != null && _pointWeights.isNotEmpty)
                    ? _saveCollection
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Guardar Registro de Recolección',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final DateTime time;

  const _TimeRow({required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label: '),
        Text(
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _PointWeightCard extends StatefulWidget {
  final RecyclingPoint point;
  final bool enabled;
  final double? initialWeight;
  final String? initialObservation;
  final Function(double) onWeightChanged;
  final Function(String) onObservationChanged;

  const _PointWeightCard({
    required this.point,
    required this.enabled,
    this.initialWeight,
    this.initialObservation,
    required this.onWeightChanged,
    required this.onObservationChanged,
  });

  @override
  State<_PointWeightCard> createState() => _PointWeightCardState();
}

class _PointWeightCardState extends State<_PointWeightCard> {
  late TextEditingController _weightController;
  late TextEditingController _obsController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.initialWeight?.toString() ?? '',
    );
    _obsController = TextEditingController(
      text: widget.initialObservation ?? '',
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: widget.enabled ? Colors.white : Colors.grey.shade100,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.location_on, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.point.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${widget.point.location} - ${widget.point.type}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _weightController,
                    enabled: widget.enabled,
                    decoration: const InputDecoration(
                      labelText: 'Peso (kg)',
                      border: OutlineInputBorder(),
                      suffixText: 'kg',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final weight = double.tryParse(value) ?? 0;
                      widget.onWeightChanged(weight);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _obsController,
                    enabled: widget.enabled,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: widget.onObservationChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
