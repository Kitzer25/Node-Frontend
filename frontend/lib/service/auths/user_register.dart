import 'package:flutter/material.dart';
import '../../theme.dart';
import 'user_login.dart';
import '../../screens/Driver/user_dashboard.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UserRegisterScreen extends StatefulWidget {
  static const String  routeName = '/register';

  const UserRegisterScreen({super.key});

  @override
  State<UserRegisterScreen> createState() => _UserRegisterScreenState();
}

class _UserRegisterScreenState extends State<UserRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _dniCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  String? _sexo;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _dniCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    final url = Uri.parse("https://proyectoiot.site/park/auth/register");

    final body = {
      "correo": _emailCtrl.text.trim(),
      "password": _passwordCtrl.text.trim(),
      "dni": _dniCtrl.text.trim(),
      "nombre": _nombreCtrl.text.trim(),
      "apellido": _apellidoCtrl.text.trim(),
      "sexo": _sexo
    };

    try {
      final resp = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(resp.body);

      if (resp.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Cuenta creada con éxito"),
            backgroundColor: AppColors.accentGreen,
          ),
        );
        Navigator.pushReplacementNamed(context, UserDashboardScreen.routeName);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Error desconocido"),
            backgroundColor: AppColors.accentRed,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Error de conexión con el servidor"),
          backgroundColor: AppColors.accentRed,
        ),
      );
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_sexo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Debes seleccionar tu sexo"),
            backgroundColor: AppColors.accentRed,
          ),
        );
        return;
      }
      _registerUser();
    }
  }

  InputDecoration _input(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: AppColors.primaryDark) : null,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primaryDark, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(color: AppColors.textDark),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              Text(
                "Crear cuenta",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 22),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nombreCtrl,
                      validator: (v) => v!.isEmpty ? "Campo obligatorio" : null,
                      decoration: _input("Nombres", icon: Icons.person),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _apellidoCtrl,
                      validator: (v) => v!.isEmpty ? "Campo obligatorio" : null,
                      decoration: _input("Apellidos", icon: Icons.person_outline),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _dniCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 8,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Ingresa un DNI";
                        if (v.length != 8) return "Debe tener 8 dígitos";
                        return null;
                      },
                      decoration: _input("DNI", icon: Icons.badge_outlined),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _emailCtrl,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Correo obligatorio";
                        if (!v.contains("@")) return "Correo inválido";
                        return null;
                      },
                      decoration: _input("Correo electrónico", icon: Icons.email),
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _sexo,
                      decoration: _input("Sexo"),
                      items: const [
                        DropdownMenuItem(value: "Masculino", child: Text("Masculino")),
                        DropdownMenuItem(value: "Femenino", child: Text("Femenino")),
                        DropdownMenuItem(value: "No decirlo", child: Text("No decirlo")),
                      ],
                      onChanged: (v) => setState(() => _sexo = v),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: _input("Contraseña", icon: Icons.lock),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Campo obligatorio";
                        if (v.length < 8) return "Mínimo 8 caracteres";
                        if (!RegExp(r'\d').hasMatch(v))
                          return "Debe contener al menos un número";
                        if (!RegExp(r'[!@#\$%\^&\*(),.?":{}|<>]').hasMatch(v))
                          return "Debe incluir un carácter especial";
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      obscureText: true,
                      decoration: _input("Confirmar contraseña", icon: Icons.lock_outline),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Campo obligatorio";
                        if (v != _passwordCtrl.text)
                          return "Las contraseñas no coinciden";
                        return null;
                      },
                    ),

                    const SizedBox(height: 26),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Registrarme",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, LoginScreen.routeName),
                child: Text(
                  "¿Ya tienes cuenta? Inicia sesión aquí",
                  style: TextStyle(color: AppColors.primaryDark),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
