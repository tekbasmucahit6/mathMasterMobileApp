import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'focus_flow/app/focus_flow_app.dart';
import 'focus_flow/features/focus/focus_controller.dart';
import 'focus_flow/services/focus_storage_service.dart';
import 'focus_flow/services/music_service.dart';
import 'focus_flow/services/notification_service.dart';
import 'focus_flow/services/premium_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();
  final storage = FocusStorageService(prefs);
  await storage.bootstrap();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => storage),
        ChangeNotifierProvider(create: (_) => PremiumService(storage)),
        ChangeNotifierProvider(create: (_) => MusicService(storage)),
        Provider(create: (_) => NotificationService()),
        ChangeNotifierProvider(
          create: (context) => FocusController(
            storage: context.read<FocusStorageService>(),
            notifications: context.read<NotificationService>(),
          ),
        ),
      ],
      child: const FocusFlowApp(),
    ),
  );
}
