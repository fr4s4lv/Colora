import 'package:flutter/material.dart';

import 'app_services.dart';
import 'ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = await AppServices.init();
  runApp(ColoraApp(app: app));
}

class ColoraApp extends StatelessWidget {
  final AppServices app;
  const ColoraApp({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Colora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE5533D),
        brightness: Brightness.light,
      ),
      home: HomeScreen(app: app),
    );
  }
}
