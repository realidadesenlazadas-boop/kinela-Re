import 'package:flutter/material.dart';
class TeamLogo extends StatelessWidget {
  const TeamLogo({super.key, this.url, this.size = 32, this.assetFallback = 'assets/logo.png'});
  final String? url; final double size; final String assetFallback;
  @override Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Image.asset(assetFallback, height: size, width: size, fit: BoxFit.cover);
    }
    return Image.network(url!, height: size, width: size, fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Image.asset(assetFallback, height: size, width: size, fit: BoxFit.cover));
  }
}
