import 'package:flutter/material.dart';

/// Logo textual simple con soporte de nombre y versión.
class AppLogo extends StatelessWidget {
  final String appName;
  final String? version;
  final double? size;
  const AppLogo({
    super.key,
    this.appName = 'K-nela Re',
    this.version,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final label = (version != null && version!.isNotEmpty)
        ? '$appName ${version!}'
        : appName;
    final iconSize = size ?? 24;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.sports_football, size: iconSize),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: (iconSize * 0.6).clamp(12, 24),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

/// Logo fijo para usar donde solo necesitas el ícono / nombre por defecto.
/// Soporta:
/// - const AppFixedLogo()
/// - const AppFixedLogo(size: 24)
class AppFixedLogo extends StatelessWidget {
  final double size;
  const AppFixedLogo({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.sports_football, size: size),
        const SizedBox(width: 8),
        Text(
          'K-nela Re',
          style: TextStyle(
            fontSize: (size * 0.6).clamp(12, 24),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
