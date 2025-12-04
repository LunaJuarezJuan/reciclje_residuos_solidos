import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/route_provider.dart';
import '../../providers/recycling_provider.dart';
import 'create_recycling_point_screen.dart';
import 'create_route_screen.dart';
import 'manage_routes_screen.dart';
import 'statistics_screen.dart';
import 'register_collection_screen.dart';
import 'view_collections_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Cargar datos iniciales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecyclingProvider>().listenToRecyclingPoints();
      context.read<RouteProvider>().listenToRoutes();
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      context.read<StatisticsProvider>().loadFacultyStatistics(startOfMonth, endOfMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final recyclingProvider = context.watch<RecyclingProvider>();
    final routeProvider = context.watch<RouteProvider>();
    final statsProvider = context.watch<StatisticsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          recyclingProvider.listenToRecyclingPoints();
          routeProvider.listenToRoutes();
          final now = DateTime.now();
          final startOfMonth = DateTime(now.year, now.month, 1);
          final endOfMonth = DateTime(now.year, now.month + 1, 0);
          await statsProvider.loadFacultyStatistics(startOfMonth, endOfMonth);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Información del usuario
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bienvenido, ${authProvider.userModel?.name ?? ''}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      authProvider.userModel?.email ?? '',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Estadísticas rápidas
            Text(
              'Resumen del Mes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.recycling,
                    title: 'Total Recolectado',
                    value: '${statsProvider.facultyStats.values.fold(0.0, (a, b) => a + b).toStringAsFixed(1)} kg',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.location_on,
                    title: 'Puntos Activos',
                    value: '${recyclingProvider.recyclingPoints.length}',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.route,
                    title: 'Rutas Totales',
                    value: '${routeProvider.routes.length}',
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.school,
                    title: 'Top Facultad',
                    value: statsProvider.getTopFaculty() ?? 'N/A',
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Acciones principales
            Text(
              'Acciones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.add_location,
              title: 'Crear Punto de Reciclaje',
              subtitle: 'Agregar nuevo punto en la UPT',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateRecyclingPointScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.add_road,
              title: 'Crear Ruta de Recolección',
              subtitle: 'Diseñar nueva ruta de recolección',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateRouteScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.route,
              title: 'Gestionar Rutas',
              subtitle: 'Ver y gestionar rutas existentes',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageRoutesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.note_add,
              title: 'Registrar Recolección',
              subtitle: 'Tomar tiempos y registrar datos reales',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterCollectionScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.list_alt,
              title: 'Ver Registros de Recolección',
              subtitle: 'Revisar todas las recolecciones guardadas',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ViewCollectionsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ActionButton(
              icon: Icons.bar_chart,
              title: 'Estadísticas Completas',
              subtitle: 'Ver análisis detallado por facultad/escuela',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StatisticsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
