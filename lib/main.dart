import 'access_gate.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state.dart'; // Debes tener AppState aquí
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AccessShell(
      child: ChangeNotifierProvider(
        create: (_) => AppState()..load(),
        child: const QuinielaApp(),
      ),
    ),
  );
}

class QuinielaApp extends StatelessWidget {
  const QuinielaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'K-nela Re',
      theme: buildDarkTheme(),
      initialRoute: SplashScreen.route,
      routes: {
        SplashScreen.route: (_) => const SplashScreen(),
        HomeScreen.route: (_) => const HomeScreen(),
      },
    );
  }
}
