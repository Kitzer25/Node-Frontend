import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../service/providers/tokenprovider.dart';
import '../../../service/providers/userprovider.dart';
import '../../../service/auths/user_login.dart';
import 'Componenets/driver/edit_account_screen.dart';

class AccountScreen extends StatefulWidget {
  static const String routeName = "/me";

  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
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

  // -----------------------------
  //   WIDGETS PARA FORMATO
  // -----------------------------

  Widget _buildInfoTile(String title, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      Text(
        value,
        style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
      ),
    ],
  );
}

Widget _buildDivider() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Container(height: 1, color: Colors.grey.shade300),
  );
}


void _confirmDeleteAccount(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Eliminar cuenta"),
      content: const Text(
        "¿Seguro que deseas eliminar permanentemente tu cuenta? "
        "Esta acción no se puede deshacer.",
      ),
      actions: [
        TextButton(
          child: const Text("Cancelar"),
          onPressed: () => Navigator.pop(context),
        ),
        TextButton(
          child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          onPressed: () {
            // Aquí harías un PATCH / DELETE
            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}


  // -----------------------------
  //   UI PRINCIPAL
  // -----------------------------

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = context.watch<UserProvider>().user;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            child: const Text("Sesión expirada. Inicia sesión."),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(context, LoginScreen.routeName);
            },
          ),
        ),
      );
    }

    // -------------------------------------
//     CUENTA – UI PROFESIONAL
// -------------------------------------
return Scaffold(
  backgroundColor: Color(0xFFF5F5F5),

  appBar: AppBar(
    elevation: 0,
    backgroundColor: Colors.white,
    foregroundColor: Colors.black87,
    title: const Text(
      "Mi Perfil",
      style: TextStyle(fontWeight: FontWeight.w600),
    ),
    actions: [
      IconButton(
        icon: const Icon(Icons.logout),
        onPressed: () {
          auth.logout();
          Navigator.pushReplacementNamed(context, LoginScreen.routeName);
        },
      )
    ],
  ),

  body: SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        // ===========================
        //      AVATAR + NOMBRE
        // ===========================
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: Offset(0, 10),
              )
            ],
          ),
          child: CircleAvatar(
            radius: 55,
            backgroundColor: Colors.grey.shade100,
            child: Icon(Icons.person, size: 65, color: Colors.blueGrey.shade700),
          ),
        ),

        const SizedBox(height: 18),

        Text(
          "${user["nombre"]} ${user["apellido"]}",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          "Conductor registrado",
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),

        const SizedBox(height: 30),

        // ===========================
        //  TARJETA DE INFORMACIÓN
        // ===========================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 12,
                offset: Offset(0, 6),
              )
            ],
          ),
          child: Column(
            children: [
              _buildInfoTile("Correo", user["correo"]),
              _buildDivider(),
              _buildInfoTile("DNI", user["dni"]),
              _buildDivider(),
              _buildInfoTile("Sexo", user["sexo"]),
              _buildDivider(),
              _buildInfoTile(
                "Fecha creación",
                user["fecha_creacion"].toString().split("T")[0],
              ),
            ],
          ),
        ),

        const SizedBox(height: 40),

        // ===========================================
        //       ACCIONES PARA EL USUARIO
        // ===========================================

        // Botón EDITAR PERFIL
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditAccountScreen()),
              );
            },
            icon: Icon(Icons.edit),
            label: const Text(
              "Editar Perfil",
              style: TextStyle(fontSize: 17),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // BOTÓN CERRAR SESIÓN
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(
                context,
                LoginScreen.routeName,
              );
            },
            icon: Icon(Icons.logout),
            label: const Text(
              "Cerrar Sesión",
              style: TextStyle(fontSize: 17),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // BOTÓN ELIMINAR CUENTA
        TextButton.icon(
          onPressed: () async {
            final auth = context.read<AuthProvider>();
            final userProv = context.read<UserProvider>();

            final ok = await userProv.deleteAccount(auth.token!);

            if (ok) {
              auth.logout();
              Navigator.pushNamedAndRemoveUntil(
                  context, LoginScreen.routeName, (route) => false);
            }

            Navigator.pop(context);
          },
          icon: Icon(Icons.delete_forever, color: Colors.red),
          label: const Text(
            "Eliminar Cuenta",
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),

        const SizedBox(height: 40),
      ],
    ),
  ),
);

  }
}
