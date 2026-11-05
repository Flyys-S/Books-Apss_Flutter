import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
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
      home: SupabaseService.isAuthenticated
          ? const MainShell()
          : const LoginScreen(),
    );
  }
}
