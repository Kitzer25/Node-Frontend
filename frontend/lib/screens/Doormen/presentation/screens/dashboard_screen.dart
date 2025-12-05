import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../../../service/providers/portero_auth_provider.dart';
import '../../../../service/providers/porteroProvider.dart';

import '../widgets/dashboard_card.dart';

class PDashboardScreen extends StatefulWidget {
  static const String routeName = '/dashboard-portero';

  const PDashboardScreen({super.key});

  @override
  State<PDashboardScreen> createState() => _PDashboardScreenState();
}

class _PDashboardScreenState extends State<PDashboardScreen> {
  bool _checkingToken = true;
  bool _tokenExpired = false;

  @override
  void initState() {
    super.initState();
    _validatePortero();
  }

  /// VALIDAR TOKEN DEL PORTERO (usando token_portero)
  Future<bool> _isTokenValid() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: "token_portero");
    if (token == null) return false;

    try {
      final parts = token.split(".");
      if (parts.length != 3) return false;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      final exp = payload["exp"];
      if (exp == null) return false;

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return exp > now;
    } catch (_) {
      return false;
    }
  }

  Future<void> _validatePortero() async {
    final valid = await _isTokenValid();

    if (!valid) {
      setState(() => _tokenExpired = true);
    } else {
      // Cargar los datos reales del portero
      await context.read<PorteroProvider>().loadPortero();
    }

    setState(() => _checkingToken = false);
  }

  /// LOGOUT DEL PORTERO
  Future<void> _logout() async {
    await context.read<PorteroAuthProvider>().logout();
    context.read<PorteroProvider>().clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.loginPortero,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingToken) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final portero = context.watch<PorteroProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Portero'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: Column(
        children: [
          if (_tokenExpired)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.red.shade100,
              child: const Text(
                "⚠ Token expirado. Debe iniciar sesión nuevamente.",
                textAlign: TextAlign.center,
              ),
            ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DashboardCard(
                  icon: Icons.local_parking,
                  title: 'Estacionamientos',
                  description: 'Ver capacidad y espacios ocupados.',
                  onTap: () {
                    if (_tokenExpired) {
                      _showTokenDialog();
                    } else {
                      Navigator.pushNamed(context, AppRoutes.parking);
                    }
                  },
                ),

                const SizedBox(height: 12),

                DashboardCard(
                  icon: Icons.person,
                  title: 'Mi Cuenta',
                  description: 'Datos del portero, turno y DNI.',
                  onTap: () {
                    if (_tokenExpired) {
                      _showTokenDialog();
                    } else {
                      Navigator.pushNamed(context, AppRoutes.porteroAccount);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showTokenDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Sesión expirada"),
        content: const Text("Tu token ha expirado. Vuelve a iniciar sesión."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            child: const Text("Ir al Login"),
          ),
        ],
      ),
    );
  }
}
