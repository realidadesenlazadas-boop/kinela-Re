// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  static const route = '/';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _glowCtrl;
  late final AnimationController _ballCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _ballCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..forward();

    // Lanzamos la sincronización ESPN al entrar y esperamos un mínimo para la animación
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final app = context.read<AppState>();

      // Mínimo visual (para que se vea la intro) + sync real
      final waitAnim = Future.delayed(const Duration(milliseconds: 1400));
      final waitSync = app.syncWeekFromEspn().timeout(const Duration(seconds: 3), onTimeout: () => null); // offline OK

      await Future.wait([waitAnim, waitSync.catchError((_) => null)]);

      if (mounted) {
        Navigator.pushReplacementNamed(context, HomeScreen.route);
      }
    });
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _ballCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neon = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B0D10), Color(0xFF141820)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Halo neón con glow animado
            AnimatedBuilder(
              animation: _glowCtrl,
              builder: (_, __) {
                final t = _glowCtrl.value; // 0..1
                final blur = 20.0 + 30.0 * t;
                final opacity = .28 + .28 * t;
                return Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: neon.withValues(alpha: opacity),
                        blurRadius: blur,
                        spreadRadius: 6,
                      ),
                    ],
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Image.asset('assets/logo.png', width: 160),
                );
              },
            ),

            // Balón animado
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _ballCtrl,
                builder: (_, __) {
                  final t = Curves.easeInOut.transform(_ballCtrl.value);
                  final dy = 140 - 220 * t;
                  final dx = -80 + 160 * t;
                  return Transform.translate(
                    offset: Offset(dx, dy),
                    child: Opacity(
                      opacity: (t < .15 || t > .85) ? t.clamp(.0, .6) : .85,
                      child: Icon(Icons.sports_football,
                          size: 36, color: Colors.brown.shade300),
                    ),
                  );
                },
              ),
            ),

            // Tagline y estado de sincronización
            Positioned(
              bottom: 120,
              child: Column(
                children: [
                  Text(
                    'Quiniela NFL — rápido y claro',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .85),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.2, color: neon),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Sincronizando con ESPN…',
                        style: TextStyle(color: Colors.white.withValues(alpha: .75)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
