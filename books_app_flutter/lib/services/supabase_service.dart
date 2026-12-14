import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://kfjyqnqpqcxxmjfgircu.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtmanlxbnFwcWN4eG1qZmdpcmN1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTM4NjEwMzgsImV4cCI6MjEwOTQzNzAzOH0.wuFY_lZpvw41OgWCkAmgI5pJGSwfzs6QHqRNo2tOjow';

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser;

  static bool get isAuthenticated => currentUser != null;

  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  static bool get hasSetPassword {
    final user = currentUser;
    if (user == null) return false;
    final provider = user.appMetadata['provider'];
    final providers = user.appMetadata['providers'];
    final isEmailProvider = provider == 'email' ||
        (providers is List && providers.contains('email'));
    if (isEmailProvider) return true;
    return user.userMetadata?['has_password'] == true ||
        user.userMetadata?['skip_password'] == true;
  }

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': displayName.trim(),
        'name': displayName.trim(),
        'has_password': true,
      },
    );
  }

  static Future<bool> signInWithGoogle() async {
    final redirectUrl = kIsWeb ? Uri.base.origin : 'io.supabase.folio://login-callback';
    return await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<UserResponse> setAccountPassword(String password) async {
    return await client.auth.updateUser(
      UserAttributes(
        password: password,
        data: {'has_password': true},
      ),
    );
  }

  static Future<UserResponse> skipPasswordSetup() async {
    return await client.auth.updateUser(
      UserAttributes(
        data: {'skip_password': true},
      ),
    );
  }

  static Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final response = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }
}

