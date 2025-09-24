
// lib/access_shell.dart
import 'package:flutter/material.dart';

class AccessShell extends StatelessWidget {
  final Widget child;
  const AccessShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Shell "passthrough": se puede ampliar para gating con contraseña.
    return child;
  }
}
