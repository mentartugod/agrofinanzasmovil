import 'package:flutter/material.dart';
import 'views/aves_corral_screen.dart';
import 'views/ganado_vacuno_screen.dart';
import 'views/aguacate_screen.dart';
import 'views/cafe_screen.dart';
import 'views/perfil_screen.dart';
import 'views/auth_screens.dart';
import 'views/finanzas_screen.dart';
import 'views/comunidad_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroFinanzas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8AC926)),
      ),
      // ── Pantalla inicial: verifica si hay sesión activa ──
      home: FutureBuilder<bool>(
        future: ApiService.isLoggedIn(),
        builder: (ctx, snap) {
          // Mientras carga → pantalla negra
          if (!snap.hasData) {
            return const Scaffold(backgroundColor: Color(0xFF0E1109));
          }
          // Si tiene token → Home, si no → Login
          return snap.data! ? const AvesCorralScreen() : const LoginScreen();
        },
      ),
      routes: {
        '/login':         (context) => const LoginScreen(),
        '/register':      (context) => const RegisterScreen(),
        '/aves-corral':   (context) => const AvesCorralScreen(),
        '/ganado-vacuno': (context) => const GanadoVacunoScreen(),
        '/aguacate':      (context) => const AguacateScreen(),
        '/cafe':          (context) => const CafeScreen(),
        '/perfil': (context) => const PerfilScreen(),
        '/finanzas':   (context) => const FinanzasScreen(),
        '/comunidad':  (context) => const ComunidadScreen(),
      },
    );
  }
}






























