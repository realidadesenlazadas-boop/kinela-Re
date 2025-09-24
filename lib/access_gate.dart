import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// =========================
///  Configuración de acceso
/// =========================
/// Sube la versión cuando quieras forzar pedir la clave nuevamente.
const int kAccessKeyVersion = 10;
const String kGrantedKey = 'access_granted_v$kAccessKeyVersion';

/// Cambia aquí tu contraseña.
const String kSecretCode = 'AMIGOS2025'; // <-- MODIFICA AQUÍ

/// AccessShell: úsalo en runApp().
/// Envuelve tu app real: mientras no haya acceso concedido, se muestra una pantalla de contraseña.
class AccessShell extends StatefulWidget {
  final Widget child;
  const AccessShell({super.key, required this.child});

  @override
  State<AccessShell> createState() => _AccessShellState();
}

class _AccessShellState extends State<AccessShell> {
  bool _checking = true;
  bool _granted = false;
  bool _busy = false;
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final allowed = prefs.getBool(kGrantedKey) ?? false;
    if (!mounted) return;
    setState(() {
      _granted = allowed;
      _checking = false;
    });
  }

  Future<void> _validate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final input = _controller.text.trim();
      if (input == kSecretCode) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(kGrantedKey, true);
        if (!mounted) return;
        setState(() => _granted = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Acceso concedido')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contraseña incorrecta')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      // Pantalla de carga mínima mientras leemos SharedPreferences
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_granted) {
      // App real, sin cascarones extras.
      return widget.child;
    }

    // Pantalla de clave — Tema oscuro consistente con el resto.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF00E5FF), // Azul neón suave
      ),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    const Icon(Icons.sports_football, size: 44),
                    const SizedBox(height: 12),
                    Text(
                      'K‑nela • Acceso',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _controller,
                      obscureText: true,
                      autofocus: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Ingresa la contraseña' : null,
                      onFieldSubmitted: (_) => _validate(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _validate,
                        icon: _busy
                            ? const SizedBox(
                                width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.login),
                        label: Text(_busy ? 'Validando…' : 'Entrar'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tip: si cambias la contraseña y quieres volver a pedirla a todos, sube kAccessKeyVersion.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}