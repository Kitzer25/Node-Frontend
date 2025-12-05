import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'modal_service.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class SocketService {
  late IO.Socket socket;

  final _secure = const FlutterSecureStorage();

  Future<void> connect() async {
    print(">>> SocketService.connect() EJECUTADO");

    final userToken = await _secure.read(key: "token_portero");
    if (userToken == null) {
      print("No hay token de portero disponible");
      return;
    }

    print(">>> Token enviado: $userToken");

    // Conectar con backend usando token en query
    socket = IO.io('http://192.168.1.10:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'query': {
        'token': userToken,
      }
    });

    socket.connect();

    socket.onConnect((_) {
      print('Conectado a WebSocket: ${socket.id}');
    });

    socket.onDisconnect((_) {
      print('Desconectado de WebSocket');
    });

    // Evento que enviamos desde Node.js
    socket.on('mqtt_data', (data) {
      final payload = Map<String, dynamic>.from(data);
      // Muestra modal global
      ModalService.showMQTTDialog(payload);
      print('Datos recibidos: $payload');
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
