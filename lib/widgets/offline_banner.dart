import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  final DateTime? cachedAt;
  const OfflineBanner({super.key, this.cachedAt});

  @override
  Widget build(BuildContext context) {
    if (cachedAt == null) return const SizedBox.shrink();
    final ts = '${cachedAt!.year}-${cachedAt!.month.toString().padLeft(2,'0')}-${cachedAt!.day.toString().padLeft(2,'0')} '
        '${cachedAt!.hour.toString().padLeft(2,'0')}:${cachedAt!.minute.toString().padLeft(2,'0')}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.shade700.withValues(alpha: 0.2),
        border: Border(
          bottom: BorderSide(color: Colors.amber.shade700, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text('Modo sin conexión · mostrando última sincronización ($ts)',
              style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
