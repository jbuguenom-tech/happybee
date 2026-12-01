import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/theme/app_theme.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/screens/home_screen.dart';
import 'package:happybee/screens/welcome_screen.dart';
import 'package:happybee/widgets/common.dart';

class HappyBeeApp extends StatelessWidget {
  const HappyBeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HappyBee',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AuthGate(),
    );
  }
}

/// Protección de rutas (SPEC-001): sin sesión solo se ve Bienvenida/Login;
/// con sesión se muestra el panel. Firebase restaura la sesión al reabrir.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      data: (user) => user == null ? const WelcomeScreen() : const HomeScreen(),
      loading: () => const SplashView(),
      error: (e, s) => Scaffold(
        body: ErrorView(message: 'Error de autenticación.\n$e'),
      ),
    );
  }
}

/// Se muestra si Firebase no está configurado (falta flutterfire configure).
class FirebaseSetupErrorApp extends StatelessWidget {
  const FirebaseSetupErrorApp({super.key, required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No se pudo iniciar Firebase.\n\n$error\n\n'
                'Revisa docs/installation.md (flutterfire configure).',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
