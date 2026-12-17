import 'package:flutter/material.dart';
import 'widgets/fond_anime.dart';
import 'screens/splash_screen.dart';
import 'store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load(); // relit la sauvegarde avant d'afficher l'app
  store.watchMidnight(); // fin des ventes flash
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Les thèmes sont construits une seule fois
  final light = AppTheme.light();
  final dark = AppTheme.dark();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      // child n'est pas reconstruit quand le store change
      child: const SplashScreen(),
      builder: (context, child) => MaterialApp(
        title: 'MiniSouk',
        debugShowCheckedModeBanner: false,
        theme: light.copyWith(scaffoldBackgroundColor: Colors.transparent),
        darkTheme: dark.copyWith(scaffoldBackgroundColor: Colors.transparent),
        builder: (context, child) => FondAnime(child: child!),
        themeMode: store.themeMode,
        home: child,
      ),
    );
  }
}
