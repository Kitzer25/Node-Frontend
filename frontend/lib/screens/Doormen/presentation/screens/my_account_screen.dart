import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../service/providers/porteroProvider.dart';
import '../../../../service/providers/portero_auth_provider.dart';

class PMyAccountScreen extends StatelessWidget {
  static const String routeName = '/portero-account';

  const PMyAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final porteroProvider = context.watch<PorteroProvider>();
    final portero = porteroProvider.user;

    if (portero == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi Cuenta"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<PorteroAuthProvider>().logout();
              context.read<PorteroProvider>().clear();

              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  "/portero-login",
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.security, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        "${portero["nombre"]} ${portero["apellido"]}",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _item("Correo", portero["correo"]),
                _item("DNI", portero["dni"]),
                _item("Sexo", portero["sexo"]),
                _item("Turno", portero["turno"] ?? "—"),
                _item("Registrado", portero["registrado"] ? "Sí" : "No"),
                _item("Fecha creación", portero["fecha_creacion"]),

                const SizedBox(height: 10),
                Text(
                  "Estos datos pertenecen al portero autenticado.",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text("$value")),
        ],
      ),
    );
  }
}
