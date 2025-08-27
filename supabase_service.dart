import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseClient get instance => Supabase.instance.client;

  static Future<void> initialize() async {
    const supabaseUrl = String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'your_supabase_url',
    );
    const supabaseAnonKey = String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'your_supabase_anon_key',
    );

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: false,
    );
  }

  // Authentication methods
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? role,
  }) async {
    return await instance.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': role ?? 'user',
      },
    );
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await instance.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await instance.auth.signOut();
  }

  static User? get currentUser => instance.auth.currentUser;
  static bool get isAuthenticated => instance.auth.currentUser != null;

  // Check if current user is admin
  static bool get isAdmin {
    final user = currentUser;
    if (user == null) return false;

    final role = user.userMetadata?['role'] as String?;
    return role == 'admin';
  }

  // Check if current user is admin or moderator
  static bool get canManage {
    final user = currentUser;
    if (user == null) return false;

    final role = user.userMetadata?['role'] as String?;
    return role == 'admin' || role == 'moderator';
  }

  // Auth state changes
  static Stream<AuthState> get authStateChanges =>
      instance.auth.onAuthStateChange;
}
