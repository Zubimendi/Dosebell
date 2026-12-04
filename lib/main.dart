import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/theme/dosebell_theme.dart';

void main() {
  runApp(const ProviderScope(child: DosebellApp()));
}

class DosebellApp extends StatelessWidget {
  const DosebellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dosebell',
      debugShowCheckedModeBanner: false,
      theme: DosebellTheme.light(),
      darkTheme: DosebellTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
