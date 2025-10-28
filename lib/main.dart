import 'dart:ui';
import 'package:flutter/material.dart';
import 'notas_uisrael.dart';

void main() => runApp(const UISRAELNotasApp());

class UISRAELNotasApp extends StatelessWidget {
  const UISRAELNotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF5B86E5);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UISRAEL - Sistema de Calificaciones',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          bodyMedium: TextStyle(height: 1.2),
        ),
      ),
      home: const HomeBienvenida(),
    );
  }
}

class HomeBienvenida extends StatelessWidget {
  const HomeBienvenida({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          // Fondo degradado
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF0E1B2E),
                  Color.lerp(const Color(0xFF0E1B2E), cs.primary, .35)!,
                ],
              ),
            ),
          ),
          // Luces
          Positioned(
            top: -120,
            left: -60,
            child: _blob(cs.primary.withOpacity(.35), 260),
          ),
          Positioned(
            bottom: -140,
            right: -40,
            child: _blob(cs.tertiary.withOpacity(.25), 300),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _glass(
                    child: Row(
                      children: [
                        const Icon(Icons.school_rounded, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Universidad Israel (UISRAEL)',
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: _glass(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Proyecto: Sistema de Calificaciones',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 12),
                          _dato('Carrera', 'Ingeniería en Informática'),
                          _dato('Paralelo', '7mo “A”'),
                          _dato('Estudiante', 'Robinson Logroño'),
                          SizedBox(height: 24),
                          Text(
                            'Descripción',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Calcula Parcial 1 y Parcial 2 a partir de Seguimiento (0.3) y Examen (0.2). '
                            'Nota Final = Parcial1 + Parcial2. Estado: Aprobado / Complementario / Reprobado.',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _glass(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotasUISRAELPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.calculate_rounded),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Ir al cálculo de notas',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(.18)),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(.10),
                Colors.white.withOpacity(.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _blob(Color c, double s) => AnimatedContainer(
    duration: const Duration(seconds: 5),
    curve: Curves.easeInOut,
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: c, blurRadius: 160, spreadRadius: 40)],
    ),
  );
}

class _dato extends StatelessWidget {
  final String t, v;
  const _dato(this.t, this.v, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$t:',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }
}
