import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/domain/entities/google_registration_info.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDataSource {
  // Legacy User ID lookup
  Future<Map<String, dynamic>?> getUserByUserId(String userId);

  // Supabase Auth sign-in
  Future<AuthResponse> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  // Supabase Auth email/password registration + public.users profile creation
  Future<UserModel> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  // User profile resolution via auth_user_id
  Future<Map<String, dynamic>?> getUserProfileByAuthId(String authUserId);

  // User profile lookup by email (fallback / verification)
  Future<Map<String, dynamic>?> getUserProfileByEmail(String email);

  // Supabase Auth sign-out
  Future<void> signOut();

  // Current session & user access
  Session? get currentSession;
  User? get currentAuthUser;

  // Update password in Supabase Auth
  Future<UserResponse> updatePassword(String newPassword);

  // Change password flow (verifies old, updates new)
  Future<bool> changePassword(
    String userId,
    String oldPassword,
    String newPassword,
  );

  // Update user's preferred ISO 4217 currency code
  Future<void> updateUserCurrency({
    required String userId,
    required String currencyCode,
  });
  Future<UserModel?> signInWithGoogle();
  Future<UserModel> completeGoogleRegistration({
    required String name,
    required String phone,
  });
  Future<GoogleRegistrationInfo?> getGoogleRegistrationInfo();
  // Supabase Auth session refresh
  Future<AuthResponse> refreshSession();

  // Supabase Auth state change stream
  Stream<AuthState> get onAuthStateChange;
}
