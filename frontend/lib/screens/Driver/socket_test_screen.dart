import 'package:flutter/material.dart';
import '../../service/service/socket_service.dart';

class SocketTestScreen extends StatefulWidget {
  static const routeName = '/socket-test';

  const SocketTestScreen({super.key});

  @override
  State<SocketTestScreen> createState() => _SocketTestScreenState();
}

class _SocketTestScreenState extends State<SocketTestScreen> {
  final SocketService socketService = SocketService();

  // Lista para almacenar los datos recibidos
  List<Map<String, dynamic>> messages = [];

  @override
  void initState() {
    super.initState();
    socketService.connect();

    // Escuchar los datos de MQTT desde WebSocket
    socketService.socket.on('mqtt_data', (data) {
      final payload = Map<String, dynamic>.from(data);

      setState(() {
        messages.add(payload);
      });

      print('Datos recibidos: $payload');
    });
  }

  @override
  void dispose() {
    socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prueba WebSocket MQTT'),
      ),
      body: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final msg = messages[index];
          final usuario = Map<String, dynamic>.from(msg['usuario']);

          return ListTile(
            leading: CircleAvatar(child: Text('${msg['estacionamiento']}')),
            title: Text('${usuario['nombre']} ${usuario['apellido']}'),
            subtitle: Text(
                'Estado: ${msg['estado']} - Placa: ${usuario['placa']}'),
          );
        },
      ),
    );
  }
}
