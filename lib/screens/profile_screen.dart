import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../state.dart';

class ProfileScreen extends StatefulWidget {
  static const route = '/profile';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nickCtrl = TextEditingController();

  static const List<String> _labels = [
    'Sin equipo',
    'Arizona',
    'Atlanta',
    'Baltimore',
    'Buffalo',
    'Carolina',
    'Chicago',
    'Cincinnati',
    'Cleveland',
    'Dallas',
    'Denver',
    'Detroit',
    'Green Bay',
    'Houston',
    'Indianapolis',
    'Jacksonville',
    'Kansas City',
    'Las Vegas',
    'LA Chargers',
    'LA Rams',
    'Miami',
    'Minnesota',
    'New England',
    'New Orleans',
    'NY Giants',
    'NY Jets',
    'Philadelphia',
    'Pittsburgh',
    'San Francisco',
    'Seattle',
    'Tampa Bay',
    'Tennessee',
    'Washington',
  ];

  String _norm(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  late final List<String> _labelsUnique;
  late final Map<String, String> _normToLabel;
  late final Map<String, String> _labelToNorm;

  String? _valueNorm;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _nickCtrl.text = s.current.nickname;

    final seen = <String>{};
    _labelsUnique = _labels.where((t) => seen.add(_norm(t))).toList();

    _normToLabel = {
      for (final label in _labelsUnique) _norm(label).toLowerCase(): label,
    };
    _labelToNorm = {
      for (final label in _labelsUnique) label: _norm(label).toLowerCase(),
    };

    final savedNorm = _norm(s.current.favoriteTeam).toLowerCase();
    _valueNorm = _normToLabel.containsKey(savedNorm) ? savedNorm : 'sin equipo';
  }

  ImageProvider? _avatarProvider(String? path) {
    if (path == null || path.isEmpty) return null;
    try {
      final f = File(path);
      if (f.existsSync()) return FileImage(f);
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final items = _labelsUnique.map((label) {
      final v = _labelToNorm[label]!;
      return DropdownMenuItem<String>(value: v, child: Text(label));
    }).toList();

    final value = items.any((it) => it.value == _valueNorm) ? _valueNorm : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundImage: _avatarProvider(state.current.avatarPath),
                child: (state.current.avatarPath == null)
                    ? Text(state.current.nickname.substring(0, 1))
                    : null,
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final picker = ImagePicker();
                  final img =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (img != null) {
                    await state.saveProfile(avatarPath: img.path);
                  }
                },
                icon: const Icon(Icons.photo),
                label: const Text('Cambiar imagen'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nickCtrl,
            decoration: const InputDecoration(
              labelText: 'Nombre/Apodo',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(value),
            initialValue: value,
            decoration: const InputDecoration(
              labelText: 'Equipo favorito',
              border: OutlineInputBorder(),
            ),
            items: items,
            onChanged: (v) => setState(() => _valueNorm = v),
            hint: const Text('Selecciona tu equipo'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final label =
                    _normToLabel[_valueNorm ?? 'sin equipo'] ?? 'Sin equipo';
                await state.saveProfile(
                  nickname: _nickCtrl.text.trim(),
                  favoriteTeam: label,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Perfil guardado')),
                );
              },
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}
