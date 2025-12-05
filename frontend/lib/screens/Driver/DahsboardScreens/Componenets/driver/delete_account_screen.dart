
import 'package:flutter/material.dart';
import 'package:parkeasy_flutter/service/auths/user_login.dart';
import 'package:parkeasy_flutter/service/providers/tokenprovider.dart';
import 'package:parkeasy_flutter/service/providers/userprovider.dart';
import 'package:provider/provider.dart';


class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final userProv = context.read<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Eliminar Cuenta"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Esta acción es permanente.",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const Text(
              "Tu cuenta será eliminada de forma irreversible.\n"
              "No podrás recuperarla después.",
            ),

            const SizedBox(height: 40),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final ok = await userProv.deleteAccount(auth.token!);

                if (ok) {
                  auth.logout();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    LoginScreen.routeName,
                    (_) => false,
                  );
                }
              },
              child: const Text("Eliminar mi cuenta definitivamente"),
            )
          ],
        ),
      ),
    );
  }
}
