// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/app_logo.dart';
import '../state.dart';

// Pantallas
import 'picks_screen.dart';
import 'winner_screen.dart';
import 'table_full_screen.dart';
import 'groups_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const route = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const PicksScreen(),
      const WinnerScreen(),
      const TableFullScreen(),
      const GroupsScreen(),
      const ProfileScreen(),
    ];

    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 12,
            title: const AppFixedLogo(size: 28),
            centerTitle: false,
          ),
          body: SafeArea(child: pages[_index]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.sports_football), label: 'Picks'),
              NavigationDestination(icon: Icon(Icons.emoji_events), label: 'Jugadores'),
              NavigationDestination(icon: Icon(Icons.grid_on), label: 'Tabla'),
              NavigationDestination(icon: Icon(Icons.groups_3), label: 'Grupos'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
            ],
          ),
        );
      },
    );
  }
}
