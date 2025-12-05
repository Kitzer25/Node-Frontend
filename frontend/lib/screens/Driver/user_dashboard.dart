import 'package:flutter/material.dart';
import '../../theme.dart';

import 'DahsboardScreens/cuenta.dart';
import 'DahsboardScreens/estacionamiento.dart';
import 'DahsboardScreens/vehiculos.dart';
import 'DahsboardScreens/qr_code.dart';

class UserDashboardScreen extends StatelessWidget {
  static const String routeName = '/dashboard';

  const UserDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const SizedBox(height: 20),

              // ============================
              //            LOGO
              // ============================
              Container(
                height: 90,
                width: 180,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'LOGO PARKEASY',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ============================
              //        TÍTULO
              // ============================
              Text(
                'Bienvenido a',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.textLight,
                ),
              ),
              Text(
                'Parkeasy',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  letterSpacing: 1.6,
                ),
              ),

              const SizedBox(height: 32),

              // ============================
              //      GRID DE OPCIONES
              // ============================
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  children: [
                    _DashboardCard(
                      title: "Estacionamientos",
                      image: Icons.local_parking,
                      onTap: () => _openScreen(context, const EstacionamientosScreen()),
                    ),
                    _DashboardCard(
                      title: "Vehículos",
                      image: Icons.directions_car_rounded,
                      onTap: () => _openScreen(context, const VehiculosScreen()),
                    ),
                    _DashboardCard(
                      title: "QR",
                      image: Icons.qr_code_scanner_rounded,
                      onTap: () => _openScreen(context, const QRScreen()),
                    ),
                    _DashboardCard(
                      title: "Cuenta",
                      image: Icons.person_outline_rounded,
                      onTap: () => _openScreen(context, const AccountScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, animation, __) {
          return FadeTransition(opacity: animation, child: screen);
        },
      ),
    );
  }
}

// ====================================
//              TARJETA
// ====================================
class _DashboardCard extends StatefulWidget {
  final String title;
  final IconData image;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.image,
    required this.onTap,
  });

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.image, size: 48, color: AppColors.primaryDark),

              const SizedBox(height: 14),

              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
