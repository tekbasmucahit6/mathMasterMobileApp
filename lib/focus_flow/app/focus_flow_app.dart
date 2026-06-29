import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/focus_storage_service.dart';
import '../theme/focus_flow_theme.dart';
import 'focus_flow_shell.dart';

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<FocusStorageService>();

    return MaterialApp(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      themeMode: storage.settings.themeMode,
      theme: FocusFlowTheme.light,
      darkTheme: FocusFlowTheme.dark,
      home: const FocusFlowShell(),
    );
  }
}
