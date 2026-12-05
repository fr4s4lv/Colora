import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import 'app_services.dart';
import 'ui/home_screen.dart';
import 'engine/plates.dart';
import 'ui/theme.dart';

bool get _isDesktop => !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_isDesktop) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      title: 'Pictura',
      size: Size(1440, 920),
      minimumSize: Size(960, 640),
      center: true,
      backgroundColor: Studio.bgDeep,
    );
    windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.maximize();
      await windowManager.show();
      await windowManager.focus();
    });
  } else {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  }
  final app = await AppServices.init();
  await loadPlates();
  runApp(PicturaApp(app: app));
}

class PicturaApp extends StatelessWidget {
  final AppServices app;
  const PicturaApp({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pictura',
      debugShowCheckedModeBanner: false,
      theme: Studio.theme(),
      home: HomeScreen(app: app),
    );
  }
}
