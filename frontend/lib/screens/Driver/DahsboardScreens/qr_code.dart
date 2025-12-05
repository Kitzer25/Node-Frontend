import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../service/providers/tokenprovider.dart';
import '../../../service/providers/userprovider.dart';

class QRScreen extends StatefulWidget {
  const QRScreen({super.key});

  @override
  State<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends State<QRScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final auth = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();

    if (auth.token != null) {
      await userProvider.loadUser(auth.token!);
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("No se pudo cargar el usuario.")),
      );
    }

    final vehiculoActivo = user["vehiculo_activo"];

    if (vehiculoActivo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Mi QR")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.warning_amber_rounded,
                    size: 60, color: Colors.orange),
                SizedBox(height: 16),
                Text(
                  "Debes seleccionar un vehículo en Mis Vehículos antes de generar tu código QR.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ✅ Datos que van dentro del QR
    final qrData = jsonEncode({
      "dni": user["dni"],
      "nombre": user["nombre"],
      "apellido": user["apellido"],
      "placa": vehiculoActivo["placa"],
    });

    return Scaffold(
      appBar: AppBar(title: const Text("Mi QR")),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF4E6),
              Color(0xFFFFD9B0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.35),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.25),
                        blurRadius: 15,
                      )
                    ],
                  ),
                  child: QrImageView(
                    data: qrData,
                    size: 250,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "${user["nombre"]} ${user["apellido"]}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text("DNI: ${user["dni"]}"),
                Text("Placa: ${vehiculoActivo["placa"]}"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
