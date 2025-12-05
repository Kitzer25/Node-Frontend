import 'package:flutter/material.dart';
import 'package:parkeasy_flutter/screens/Doormen/data/services/parking_portero_service.dart';

import '../../data/models/parking_lot.dart';
import '../../data/services/auth_service.dart';

class PParkingScreen extends StatefulWidget {
  static const String routeName = '/parking-portero';

  const PParkingScreen({super.key});

  @override
  State<PParkingScreen> createState() => _ParkingScreenState();
}

class _ParkingScreenState extends State<PParkingScreen> {
  final ParkingPorteroService _parkingService = ParkingPorteroService();
  final AuthService _authService = AuthService();

  late Future<List<ParkingLot>> _future;

  @override
  void initState() {
    super.initState();
    _future = _parkingService.getEstacionamientos();
  }

  Future<void> _handleUnauthenticated() async {
    await _authService.logout();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Token expirado. Inicie sesión nuevamente.'),
      ),
    );

    Navigator.of(context).pop(); // volver al dashboard-portero
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estacionamientos'),
      ),
      body: FutureBuilder<List<ParkingLot>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ====== ERROR HANDLING ======
          if (snapshot.hasError) {
            final error = snapshot.error;

            if (error is UnauthenticatedException) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _handleUnauthenticated();
              });
              return const SizedBox.shrink();
            }

            return Center(
              child: Text(
                'Error al cargar estacionamientos:\n$error',
                textAlign: TextAlign.center,
              ),
            );
          }

          // ====== DATA ======
          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(
              child: Text('No hay estacionamientos disponibles.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final parking = data[index];
              final porcentaje = parking.porcentajeOcupado;
              final porcentajeTexto = (porcentaje * 100).toStringAsFixed(1);
              final libreTexto =
                  (parking.porcentajeLibre * 100).toStringAsFixed(1);

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parking.nombre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Estado: ${parking.estado}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Capacidad total: ${parking.totalCapacidad} | Ocupados: ${parking.totalOcupados}',
                      ),
                      const SizedBox(height: 8),

                      LinearProgressIndicator(
                        value: porcentaje,
                        minHeight: 10,
                      ),
                      const SizedBox(height: 4),

                      Text(
                        'Ocupado: $porcentajeTexto%  |  Libre: $libreTexto%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),

                      const Divider(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildCounter(
                            icon: Icons.directions_car,
                            label: 'Autos',
                            total: parking.capacidadAuto,
                            ocupados: parking.ocupadosAuto,
                          ),
                          _buildCounter(
                            icon: Icons.electric_scooter,
                            label: 'Motos',
                            total: parking.capacidadMoto,
                            ocupados: parking.ocupadosMoto,
                          ),
                          _buildCounter(
                            icon: Icons.pedal_bike,
                            label: 'Bicis',
                            total: parking.capacidadBici,
                            ocupados: parking.ocupadosBici,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCounter({
    required IconData icon,
    required String label,
    required int total,
    required int ocupados,
  }) {
    final libres = total - ocupados;

    return Column(
      children: [
        Icon(icon),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text('Ocupados: $ocupados'),
        Text('Libres: $libres'),
      ],
    );
  }
}
