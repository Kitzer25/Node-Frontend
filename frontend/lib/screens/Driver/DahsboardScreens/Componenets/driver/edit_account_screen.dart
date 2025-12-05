import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../service/providers/userprovider.dart';
import '../../../../../service/providers/tokenprovider.dart';
import 'change_psswd_screen.dart';

class EditAccountScreen extends StatefulWidget {
  const EditAccountScreen({super.key});

  @override
  State<EditAccountScreen> createState() => _EditAccountScreenState();
}

class _EditAccountScreenState extends State<EditAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombreCtrl;
  late TextEditingController apellidoCtrl;
  late TextEditingController dniCtrl;
  late TextEditingController sexoCtrl;
  late TextEditingController correoCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user!;

    nombreCtrl = TextEditingController(text: user["nombre"]);
    apellidoCtrl = TextEditingController(text: user["apellido"]);
    dniCtrl = TextEditingController(text: user["dni"]);
    sexoCtrl = TextEditingController(text: user["sexo"]);
    correoCtrl = TextEditingController(text: user["correo"]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Perfil"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input("Nombre", nombreCtrl),
              _input("Apellido", apellidoCtrl),
              _input("DNI", dniCtrl),
              _input("Sexo", sexoCtrl),
              _input("Correo", correoCtrl),

              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blueGrey.shade700,
                ),
                child: const Text("Guardar Cambios", style: TextStyle(fontSize: 17)),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final data = {
                    "nombre": nombreCtrl.text,
                    "apellido": apellidoCtrl.text,
                    "dni": dniCtrl.text,
                    "sexo": sexoCtrl.text,
                    "correo": correoCtrl.text,
                  };

                  final ok = await userProvider.updateProfile(auth.token!, data);

                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Perfil actualizado correctamente")),
                    );
                    Navigator.pop(context);
                  }
                },
              ),

              const SizedBox(height: 15),

              TextButton(
                child: const Text("Cambiar Contraseña"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
