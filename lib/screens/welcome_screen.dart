import 'package:flutter/material.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/screens/auth_screen.dart';
import 'package:happybee/widgets/common.dart';

/// Pantalla de bienvenida (captura 1 de Google Play).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [BrandColors.skyMist, BrandColors.cream],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const Spacer(),
                Image.asset('assets/brand/logo/logo_principal.png', width: 300),
                const SizedBox(height: 24),
                Text(
                  '¡Cepillarse es un juego!',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Acompaña a tu hijo/a en una rutina de cepillado guiada de 2 minutos '
                  'y sigue su progreso desde tu panel de apoderado.',
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                WideButton(
                  label: 'Crear cuenta',
                  icon: Icons.person_add_alt_1,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AuthScreen(startInRegister: true),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                WideButton(
                  label: 'Ya tengo cuenta',
                  outlined: true,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Para apoderados · niños de 7 a 12 años',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
