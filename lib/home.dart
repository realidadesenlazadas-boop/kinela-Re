
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('K-nela Re')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sports_football, size: 56, color: cs.primary),
            const SizedBox(height: 12),
            const Text('Home de ejemplo — reemplázame por tu pantalla real'),
          ],
        ),
      ),
    );
  }
}
