import 'package:flutter/material.dart';
import 'package:parkeasy_flutter/screens/Doormen/presentation/screens/my_account_screen.dart';
import 'package:parkeasy_flutter/screens/Driver/DahsboardScreens/cuenta.dart';
import 'package:parkeasy_flutter/service/service/modal_service.dart';
import 'theme.dart';
import 'service/auths/user_login.dart';
import 'service/auths/user_register.dart';
import 'screens/Driver/user_dashboard.dart';
import 'package:provider/provider.dart';
import 'service/providers/tokenprovider.dart';
import './service/providers/userprovider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import './screens/Doormen/presentation/screens/login_screen.dart';
import './screens/Doormen/presentation/screens/dashboard_screen.dart';
import './screens/Doormen/presentation/screens/parking_screen.dart';
import 'service/providers/portero_auth_provider.dart';
import 'service/providers/porteroProvider.dart';
import './screens/Driver/socket_test_screen.dart';
import 'service/providers/vehiculos_provider.dart';

import './service/service/socket_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const secure = FlutterSecureStorage();
  final savedToken = await secure.read(key: "token");

  runApp(
    MultiProvider(
      providers: [
         // Conductor
        ChangeNotifierProvider(
          create: (_) => AuthProvider(initialToken: savedToken),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),

        // Portero
        ChangeNotifierProvider(
          create: (_) => PorteroAuthProvider(),
        ),
        ChangeNotifierProvider(create: (_) => PorteroProvider()
        ),

        ChangeNotifierProvider(create: (_) => VehiculosProvider()),
      ],
      child: ParkeasyApp(),
    ),
  );
}

class ParkeasyApp extends StatelessWidget {

  final SocketService socketService = SocketService();

  ParkeasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    socketService.connect();

    return MaterialApp(
      title: 'Parkeasy',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      navigatorKey: ModalService.navigatorKey,

      // Siempre inicia en login de CONDUCTOR
      initialRoute: LoginScreen.routeName,

      routes: {
        // --- Pantalla de prueba WebSocket ---
        SocketTestScreen.routeName: (_) => const SocketTestScreen(),

        // --- CONDUCTOR ---
        LoginScreen.routeName: (_) => const LoginScreen(),
        UserRegisterScreen.routeName: (_) => const UserRegisterScreen(),
        UserDashboardScreen.routeName: (_) => const UserDashboardScreen(),
        AccountScreen.routeName: (_) => const AccountScreen(),

        // --- PORTERO ---
        PLoginScreen.routeName: (_) => const PLoginScreen(),
        PDashboardScreen.routeName: (_) => const PDashboardScreen(),
        PParkingScreen.routeName: (_) => const PParkingScreen(),
        PMyAccountScreen.routeName: (_) => const PMyAccountScreen(),
      },
    );
  }
}