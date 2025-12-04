import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/recycling_provider.dart';
import '../../models/recycling_point.dart';
import '../../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

class CreateRecyclingPointScreen extends StatefulWidget {
  const CreateRecyclingPointScreen({super.key});

  @override
  State<CreateRecyclingPointScreen> createState() => _CreateRecyclingPointScreenState();
}

class _CreateRecyclingPointScreenState extends State<CreateRecyclingPointScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _facultyController = TextEditingController();
  final LocationService _locationService = LocationService();
  
  String _selectedType = 'Plástico';
  Position? _currentPosition;
  bool _isLoadingLocation = false;

  final List<String> _wasteTypes = [
    'Plástico',
    'Papel',
    'Vidrio',
    'Orgánico',
    'Metal',
    'Electrónico',
    'Mixto',
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _facultyController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final position = await _locationService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al obtener ubicación: $e')),
        );
      }
    }
  }

  Future<void> _createPoint() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Obteniendo ubicación, espera un momento...')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final recyclingProvider = context.read<RecyclingProvider>();

    final point = RecyclingPoint(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      faculty: _facultyController.text.trim(),
      type: _selectedType,
      createdAt: DateTime.now(),
      createdBy: authProvider.user!.uid,
    );

    final success = await recyclingProvider.createRecyclingPoint(
      name: point.name,
      location: point.location,
      latitude: point.latitude,
      longitude: point.longitude,
      faculty: point.faculty,
      type: point.type,
      createdBy: point.createdBy,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Punto de reciclaje creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(recyclingProvider.errorMessage ?? 'Error al crear punto'),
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
        title: const Text('Crear Punto de Reciclaje'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ubicación actual
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Ubicación GPS',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_isLoadingLocation)
                        const Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Obteniendo ubicación...'),
                          ],
                        )
                      else if (_currentPosition != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              'Lon: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _getCurrentLocation,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Actualizar ubicación'),
                            ),
                          ],
                        )
                      else
                        TextButton.icon(
                          onPressed: _getCurrentLocation,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar obtener ubicación'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Nombre del punto
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre del punto *',
                  hintText: 'Ej: Punto de Reciclaje - Pabellón A',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingrese el nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Ubicación descriptiva
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Descripción de ubicación *',
                  hintText: 'Ej: Pabellón A, 1er piso, al lado de la cafetería',
                  prefixIcon: const Icon(Icons.place),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor describa la ubicación';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Facultad
              TextFormField(
                controller: _facultyController,
                decoration: InputDecoration(
                  labelText: 'Facultad *',
                  hintText: 'Ej: Facultad de Ingeniería',
                  prefixIcon: const Icon(Icons.school),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingrese la facultad';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Tipo de residuo
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Tipo de residuo *',
                  prefixIcon: const Icon(Icons.recycling),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _wasteTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              // Botón crear
              Consumer<RecyclingProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _createPoint,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Crear Punto de Reciclaje',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
