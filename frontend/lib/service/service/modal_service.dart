import 'package:flutter/material.dart';

class ModalService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void showMQTTDialog(Map<String, dynamic> payload) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final usuario = Map<String, dynamic>.from(payload['usuario']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Estacionamiento ${payload['estacionamiento']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Estado: ${payload['estado']}'),
            Text('Usuario: ${usuario['nombre']} ${usuario['apellido']}'),
            Text('Placa: ${usuario['placa']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          )
        ],
      ),
    );
  }
}
