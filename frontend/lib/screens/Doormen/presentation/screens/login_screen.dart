import 'package:flutter/material.dart';
import 'package:parkeasy_flutter/service/providers/porteroProvider.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../../../theme.dart';

// PROVIDER DEL PORTERO
import '../../../../service/providers/portero_auth_provider.dart';

import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';


class PLoginScreen extends StatefulWidget {
  static const String routeName = '/login-portero';

  const PLoginScreen({super.key});

  @override
  State<PLoginScreen> createState() => _PLoginScreenState();
}

class _PLoginScreenState extends State<PLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateCorreo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    if (!value.contains('@')) {
      return 'Ingrese un correo válido';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (value.length < 6) {
      return 'La contraseña es muy corta';
    }
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final porteroAuth = context.read<PorteroAuthProvider>();

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final ok = await porteroAuth.login(
        _correoController.text.trim(),
        _passwordController.text.trim(),
      );

      if (ok) {
        await context.read<PorteroProvider>().loadPortero();

        Navigator.pushReplacementNamed(context, AppRoutes.dashboardPortero);
        return;
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error inesperado. Inténtelo nuevamente.';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _fillDemo() async {
    _correoController.text = 'portero1@gmal.com';
    _passwordController.text = 'Porter1@';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.local_parking, size: 64),
                const SizedBox(height: 12),
                Text(
                  'Panel de Porteros',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Inicio de sesión',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Correo institucional',
                        controller: _correoController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateCorreo,
                      ),

                      const SizedBox(height: 16),

                      CustomTextField(
                        label: 'Contraseña',
                        controller: _passwordController,
                        obscureText: true,
                        validator: _validatePassword,
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _fillDemo,
                          child: const Text('Usar credenciales'),
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (_errorMessage != null) ...[
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                      ],

                      CustomButton(
                        text: 'Ingresar',
                        loading: _loading,
                        onPressed: _login,
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "¿Eres conductor?",
                            style: TextStyle(color: Colors.black54),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                  context, "/login");
                            },
                            child: Text(
                              "Ir al login de Conductor",
                              style: TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
