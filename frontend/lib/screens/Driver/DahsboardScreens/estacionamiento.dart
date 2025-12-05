import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../service/providers/userprovider.dart';
import '../../../service/providers/tokenprovider.dart';
import 'Componenets/park/card_park.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EstacionamientosScreen extends StatefulWidget {
const EstacionamientosScreen({super.key});

@override
State<EstacionamientosScreen> createState() => _EstacionamientosScreenState();
}

class _EstacionamientosScreenState extends State<EstacionamientosScreen> {
  bool _loading = true;
  List<dynamic> estacionamientos = [];
  int total = 0;

  @override
  void initState() {
  super.initState();
  _loadUser();
}

Future<void> _loadUser() async {
  try {
  final auth = context.read<AuthProvider>();
  final userProvider = context.read<UserProvider>();


    if (auth.token != null) {  
      await userProvider.loadUser(auth.token!);  
    }  

    await fetchEstacionamientos();  
  } catch (e) {  
    print("ERROR EN _loadUser: $e");  
  }  

  setState(() => _loading = false);  
}

Future<void> fetchEstacionamientos() async {
try {
  final auth = context.read<AuthProvider>();
  final token = auth.token;


    final response = await http.get(  
      Uri.parse("https://proyectoiot.site/park/estacionamientos"),  
      headers: {  
        "Authorization": "Bearer $token",  
        "Content-Type": "application/json"  
      },  
    );  

    print("STATUS: ${response.statusCode}");  
    print("BODY: ${response.body}");  

    if (response.statusCode == 200) {  
      final data = jsonDecode(response.body);  

      if (data is Map) {  
        total = data["total"] ?? 0;  
        estacionamientos = data["estacionamientos"] ?? [];  
      } else {  
        throw Exception("Formato inesperado del servidor");  
      }  
    } else {  
      throw Exception("Error HTTP ${response.statusCode}");  
    }  
  } catch (e) {  
    print("ERROR EN fetchEstacionamientos: $e");  
    estacionamientos = [];  
  }  
}

@override
  Widget build(BuildContext context) {
  if (_loading) {
  return const Scaffold(
  body: Center(child: CircularProgressIndicator()),
  );
}

return Scaffold(  
  backgroundColor: const Color(0xFF121212),  
  appBar: AppBar(  
    backgroundColor: Colors.black,  
    title: const Text("Estacionamientos"),  
  ),  
  body: Column(  
    children: [  
      Padding(  
        padding: const EdgeInsets.all(8.0),  
        child: Text(  
          "Total de estacionamientos: $total",  
          style: const TextStyle(color: Colors.white, fontSize: 16),  
        ),  
      ),  
      Expanded(  
        child: ListView.builder(  
          itemCount: estacionamientos.length,  
          itemBuilder: (context, index) {  
            final estacionamiento = estacionamientos[index];  

            // Aseguramos que no sean null  
            estacionamiento["ocupados_auto"] ??= 0;  
            estacionamiento["ocupados_moto"] ??= 0;  
            estacionamiento["ocupados_bici"] ??= 0;    
            estacionamiento["estado"] ??= "Desconocido";  

            return ParkingCard(estacionamiento: estacionamiento);  
          },  
        ),  
      ),  
    ],  
  ),  
);  
}
}
