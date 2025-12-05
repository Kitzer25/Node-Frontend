import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../service/providers/vehiculos_provider.dart';
import '../../../service/providers/tokenprovider.dart';
import 'Componenets/editar_vehiculo_screen.dart';

// ===============================
//   LISTAS DE MARCAS Y MODELOS
// ===============================
final Map<String, List<String>> marcasPorTipo = {
  "Automovil": ["Toyota", "Kia", "Hyundai"],
  "Motocicleta": ["Honda", "Bajaj", "Wanxin"],
  "Bicicleta": ["Monack", "Goliat", "Box Bike"]
};

final Map<String, List<String>> modelosPorMarca = {
  // Autos
  "Toyota": ["Corolla", "Yaris", "RAV4", "Hilux", "Prius"],
  "Kia": ["Rio", "Picanto", "Sportage", "Cerato", "Sorento"],
  "Hyundai": ["Elantra", "Tucson", "Santa Fe", "Accent", "Kona"],

  // Motos
  "Honda": ["CB190", "XR150", "Elite 125", "Wave110", "Twister"],
  "Bajaj": ["Pulsar 180", "Pulsar NS200", "Boxer150", "Discover125", "Avenger"],
  "Wanxin": ["WK150", "WK250", "WK300", "Urban150", "Urban250"],

  // Bicicletas
  "Monack": ["M-Rider", "Urban X", "Trail 500", "Speedster", "Compact"],
  "Goliat": ["GX100", "Urban Pro", "FatBoy", "TrailX", "CompLite"],
  "Box Bike": ["BBX200", "CityLine", "TrailMaster", "FoldPro", "SpeedLine"],
};

class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  final _formKey = GlobalKey<FormState>();

  final _placaCtrl = TextEditingController();
  final _marcaCtrl = TextEditingController();
  final _modeloCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _puertasCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  String _tipoVehiculo = "Automovil";
  bool _loading = false;
  bool _userLoading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    final vehProv = context.read<VehiculosProvider>();

    if (auth.token != null) {
      await vehProv.loadVehiculos(auth.token!);
    }

    setState(() => _userLoading = false);
  }

  Future<void> _activarVehiculo(int idVehiculo) async {
    final token = context.read<AuthProvider>().token;
    final vehProv = context.read<VehiculosProvider>();

    final ok = await vehProv.selectVehiculo(token!, idVehiculo);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo activo actualizado")),
      );
    }
  }

  void _confirmDelete(dynamic vehiculo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar vehículo"),
        content: Text("¿Seguro que deseas eliminar el vehículo ${vehiculo["placa"]}?"),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              await _deleteVehiculo(vehiculo["id_vehiculo"]);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deleteVehiculo(int id) async {
    final token = context.read<AuthProvider>().token;
    final vehProv = context.read<VehiculosProvider>();

    final ok = await vehProv.deleteVehiculo(token!, id);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo eliminado")),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Error al eliminar")));
    }
  }

  String? placaValidator(String? v) {
    if (v == null || v.isEmpty) return "Campo obligatorio";

    final auto = RegExp(r'^[A-Z]{3}-[0-9]{3}$');
    final moto = RegExp(r'^[A-Z]{3}-[0-9]{4}$');

    if (_tipoVehiculo == "Automovil" && !auto.hasMatch(v)) {
      return "Formato esperado: ABC-123";
    }
    if (_tipoVehiculo == "Motocicleta" && !moto.hasMatch(v)) {
      return "Formato esperado: ABC-1234";
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final vehProv = context.read<VehiculosProvider>();

    final payload = {
      "placa": _placaCtrl.text.trim(),
      "tipo_vehiculo": _tipoVehiculo,
      "marca": _marcaCtrl.text.trim(),
      "modelo": _modeloCtrl.text.trim(),
      "color": _colorCtrl.text.trim(),
      "nro_puertas": _tipoVehiculo == "Automovil"
          ? int.tryParse(_puertasCtrl.text)
          : null,
      "observaciones":
          _obsCtrl.text.isEmpty ? null : _obsCtrl.text.trim(),
    };

    setState(() => _loading = true);

    final resp = await vehProv.createVehiculo(token!, payload);

    setState(() => _loading = false);

    if (resp != null && resp["message"] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo registrado")),
      );
      _formKey.currentState!.reset();
      _marcaCtrl.clear();
      _modeloCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resp?["message"] ?? "Error")),
      );
    }
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    _marcaCtrl.dispose();
    _modeloCtrl.dispose();
    _colorCtrl.dispose();
    _puertasCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    String label,
    TextEditingController ctrl, {
    bool required = false,
    TextInputType? type,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type ?? TextInputType.text,
      validator: validator ??
          (v) {
            if (required && (v == null || v.isEmpty)) {
              return "Campo obligatorio";
            }
            return null;
          },
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_userLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Registrar Vehículo")),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =====================
            // FORMULARIO
            // =====================
            Expanded(
              flex: 1,
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text("Placa",
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 6),
                      _buildTextField(
                        "Ej: ABC-123",
                        _placaCtrl,
                        required: true,
                        validator: placaValidator,
                      ),
                      const SizedBox(height: 20),

                      Text("Tipo de vehículo",
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 6),

                      DropdownButtonFormField<String>(
                        value: _tipoVehiculo,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                        items: ["Automovil", "Motocicleta", "Bicicleta"]
                            .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t),
                                ))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _tipoVehiculo = v!;
                            _marcaCtrl.clear();
                            _modeloCtrl.clear();
                          });
                        },
                      ),
                      const SizedBox(height: 20),

                      Text("Marca",
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 6),

                      DropdownButtonFormField<String>(
                        value: marcasPorTipo[_tipoVehiculo]!
                                .contains(_marcaCtrl.text)
                            ? _marcaCtrl.text
                            : null,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                        hint: const Text("Selecciona una marca"),
                        items: marcasPorTipo[_tipoVehiculo]!
                            .map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m),
                                ))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _marcaCtrl.text = v!;
                            _modeloCtrl.clear();
                          });
                        },
                        validator: (v) =>
                            v == null ? "Seleccione una marca" : null,
                      ),
                      const SizedBox(height: 20),

                      Text("Modelo",
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 16)),
                      const SizedBox(height: 6),

                      DropdownButtonFormField<String>(
                        value: modelosPorMarca[_marcaCtrl.text]
                                        ?.contains(_modeloCtrl.text) ==
                                    true
                            ? _modeloCtrl.text
                            : null,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                        hint: const Text("Selecciona un modelo"),
                        items: (_marcaCtrl.text.isEmpty
                                ? <String>[]
                                : modelosPorMarca[_marcaCtrl.text]!)
                            .map((m) =>
                                DropdownMenuItem<String>(
                                    value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) {
                          setState(() => _modeloCtrl.text = v!);
                        },
                        validator: (v) =>
                            v == null ? "Seleccione un modelo" : null,
                      ),
                      const SizedBox(height: 20),

                      _buildTextField("Color", _colorCtrl, required: true),
                      const SizedBox(height: 20),

                      if (_tipoVehiculo == "Automovil")
                        _buildTextField(
                          "Número de puertas",
                          _puertasCtrl,
                          type: TextInputType.number,
                        ),
                      const SizedBox(height: 20),

                      _buildTextField("Observaciones", _obsCtrl),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: Colors.blueGrey.shade700,
                          ),
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? CircularProgressIndicator(color: Colors.white)
                              : const Text("Registrar Vehículo",
                                  style: TextStyle(fontSize: 17)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // =====================
            // LISTA DE VEHÍCULOS
            // =====================
            Expanded(
              flex: 1,
              child: Consumer<VehiculosProvider>(
                builder: (_, vehProv, __) {
                  if (vehProv.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (vehProv.vehiculos.isEmpty) {
                    return const Center(child: Text("No tienes vehículos registrados"));
                  }

                  return ListView.builder(
                    itemCount: vehProv.vehiculos.length,
                    itemBuilder: (context, i) {
                      final v = vehProv.vehiculos[i];

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${v['placa']}  •  ${v['tipo']}",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text("Marca: ${v['marca']}",
                                  style: TextStyle(color: Colors.grey[700])),
                              Text("Modelo: ${v['modelo']}",
                                  style: TextStyle(color: Colors.grey[700])),
                              Text("Color: ${v['color']}",
                                  style: TextStyle(color: Colors.grey[700])),
                              if (v["tipo"] == "Automovil")
                                Text("Puertas: ${v["nro_puertas"] ?? '-'}",
                                    style: TextStyle(color: Colors.grey[700])),
                              const SizedBox(height: 6),
                              Text(
                                "Obs: ${v['observaciones'] ?? '—'}",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(Icons.check, color: Colors.green),
                                    label: const Text("Seleccionar"),
                                    onPressed: () => _activarVehiculo(v["id_vehiculo"]),
                                  ),
                                  TextButton.icon(
                                    icon: const Icon(Icons.edit, color: Colors.blueGrey),
                                    label: const Text("Editar"),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditarVehiculoScreen(vehiculo: v),
                                        ),
                                      );

                                      final token =
                                          context.read<AuthProvider>().token!;
                                      await vehProv.loadVehiculos(token);
                                    },
                                  ),
                                  TextButton.icon(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    label: const Text("Eliminar"),
                                    onPressed: () => _confirmDelete(v),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )

          ],
        ),
      ),
    );
  }
}
