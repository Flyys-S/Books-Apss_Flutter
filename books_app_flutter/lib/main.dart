import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth/create_password_screen.dart';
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
      home: StreamBuilder<AuthState>(
        stream: SupabaseService.authStateChanges,
        builder: (context, snapshot) {
          // Still waiting for first auth event
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData &&
              SupabaseService.client.auth.currentSession == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final session = snapshot.hasData
              ? snapshot.data?.session
              : SupabaseService.client.auth.currentSession;

          if (session != null) {
            if (!SupabaseService.hasSetPassword) {
              return const CreatePasswordScreen();
            }
            return const MainShell();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
