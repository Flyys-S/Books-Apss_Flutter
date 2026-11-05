import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FolioApp());
}

class FolioApp extends StatelessWidget {
  const FolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Folio - Soft Notion Book App',
      debugShowCheckedModeBanner: false,
      theme: FolioTheme.lightTheme,
      home: const MainShell(),
    );
  }
}
