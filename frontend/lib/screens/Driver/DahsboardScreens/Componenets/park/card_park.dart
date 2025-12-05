import 'package:flutter/material.dart';

class ParkingCard extends StatelessWidget {
  final Map estacionamiento;

  const ParkingCard({super.key, required this.estacionamiento});

  @override
  Widget build(BuildContext context) {
    final autoDisp = estacionamiento["ocupados_auto"];
    final motoDisp = estacionamiento["ocupados_moto"];
    final biciDisp = estacionamiento["ocupados_bici"];

    final autoCap = estacionamiento["capacidad_auto"];
    final motoCap = estacionamiento["capacidad_moto"];
    final biciCap = estacionamiento["capacidad_bici"];

    return Card(
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TÍTULO
            Text(
              estacionamiento["nombre"] ?? "Estacionamiento",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Estado: ${estacionamiento["estado"]}",
              style: TextStyle(
                color: estacionamiento["estado"] == "Disponible"
                    ? Colors.greenAccent
                    : Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 14),

            // INFORMACIÓN DE ESPACIOS
            _rowInfo("Autos", autoDisp, autoCap, Colors.blueAccent),
            _rowInfo("Motos", motoDisp, motoCap, Colors.orangeAccent),
            _rowInfo("Bicis", biciDisp, biciCap, Colors.pinkAccent),
          ],
        ),
      ),
    );
  }

  Widget _rowInfo(String label, int libres, int total, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
          Text(
            "$libres / $total",
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
