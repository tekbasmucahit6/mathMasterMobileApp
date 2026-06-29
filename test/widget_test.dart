import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mathMaster/focus_flow/app/focus_flow_app.dart';
import 'package:mathMaster/focus_flow/features/focus/focus_controller.dart';
import 'package:mathMaster/focus_flow/services/focus_storage_service.dart';
import 'package:mathMaster/focus_flow/services/music_service.dart';
import 'package:mathMaster/focus_flow/services/notification_service.dart';
import 'package:mathMaster/focus_flow/services/premium_service.dart';

void main() {
  testWidgets('FocusFlow opens on the focus screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = FocusStorageService(prefs);
    await storage.bootstrap();

    await tester.pumpWidget(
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

    expect(find.text('FocusFlow'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
