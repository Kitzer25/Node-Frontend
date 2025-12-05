import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../../../service/providers/tokenprovider.dart';

class EditarVehiculoScreen extends StatefulWidget {
  final Map<String, dynamic> vehiculo;

  const EditarVehiculoScreen({super.key, required this.vehiculo});

  @override
  State<EditarVehiculoScreen> createState() => _EditarVehiculoScreenState();
}

class _EditarVehiculoScreenState extends State<EditarVehiculoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController placaCtrl;
  late TextEditingController marcaCtrl;
  late TextEditingController modeloCtrl;
  late TextEditingController colorCtrl;
  late TextEditingController obsCtrl;

  late String tipo;

  @override
  void initState() {
    super.initState();

    final v = widget.vehiculo;

    placaCtrl = TextEditingController(text: v["placa"]);
    marcaCtrl = TextEditingController(text: v["marca"]);
    modeloCtrl = TextEditingController(text: v["modelo"]);
    colorCtrl = TextEditingController(text: v["color"]);
    obsCtrl = TextEditingController(text: v["observaciones"]);

    tipo = v["tipo"];
  }

  Future<void> updateVehiculo() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final idVehiculo = widget.vehiculo["id_vehiculo"];

    final payload = {
      "placa": placaCtrl.text,
      "tipo": tipo,
      "marca": marcaCtrl.text,
      "modelo": modeloCtrl.text,
      "color": colorCtrl.text,
      "observaciones": obsCtrl.text
    };

    final res = await http.patch(
      Uri.parse("https://proyectoiot.site/park/vehiculos/$idVehiculo"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(payload),
    );

    if (res.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo actualizado")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al actualizar")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar Vehículo")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: placaCtrl,
                decoration: const InputDecoration(labelText: "Placa"),
              ),
              TextFormField(
                controller: marcaCtrl,
                decoration: const InputDecoration(labelText: "Marca"),
              ),
              TextFormField(
                controller: modeloCtrl,
                decoration: const InputDecoration(labelText: "Modelo"),
              ),
              TextFormField(
                controller: colorCtrl,
                decoration: const InputDecoration(labelText: "Color"),
              ),
              TextFormField(
                controller: obsCtrl,
                decoration: const InputDecoration(labelText: "Observaciones"),
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: updateVehiculo,
                child: const Text("Guardar cambios"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
