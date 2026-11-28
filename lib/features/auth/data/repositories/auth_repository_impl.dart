import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:bizos/features/auth/domain/entities/google_registration_info.dart';
import 'package:bizos/features/shortcut/domain/repositories/shortcut_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:bizos/core/config/auth_config.dart';
import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final ShortcutRepository shortcutRepository;
  static const String _userKey = 'logged_in_user';

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.shortcutRepository,
  });

  @override
  Future<UserModel> login(String emailOrUserId, String password) async {
    if (AuthConfig.useSupabaseAuth) {
      return _loginWithSupabaseAuth(emailOrUserId, password);
    } else {
      return _loginLegacy(emailOrUserId, password);
    }
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final userModel = await authRemoteDataSource.registerWithEmailAndPassword(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      // Store logged-in user locally WITHOUT password
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userKey,
        jsonEncode(userModel.toJson(includePassword: false)),
      );

      return userModel;
    } on AppAuthException {
      rethrow;
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  Future<UserModel> _loginWithSupabaseAuth(
    String email,
    String password,
  ) async {
    try {
      final authResponse = await authRemoteDataSource
          .signInWithEmailAndPassword(email: email, password: password);

      final authUserId = authResponse.user?.id;
      if (authUserId == null) {
        throw ServerException(
          'Authentication succeeded but user identity is missing.',
        );
      }

      // Resolve existing public.users profile using auth_user_id
      var profile = await authRemoteDataSource.getUserProfileByAuthId(
        authUserId,
      );

      // Optional fallback by email if mapped auth_user_id is not yet populated
      if (profile == null && AuthConfig.fallbackProfileByEmail) {
        profile = await authRemoteDataSource.getUserProfileByEmail(email);
      }

      if (profile == null) {
        // User authenticated in Supabase Auth, but no matching profile in public.users
        await authRemoteDataSource.signOut();
        throw UserNotFoundException(
          'Profile not found for this account. Please contact administrator.',
        );
      }

      // Account status check
      final status = profile['status']?.toString().toLowerCase();
      final isActive = profile['is_active'];
      if (status == 'inactive' || isActive == false) {
        await authRemoteDataSource.signOut();
        throw AccountInactiveException();
      }

      final userModel = UserModel.fromJson(profile);

      // Store logged-in user locally WITHOUT password
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userKey,
        jsonEncode(userModel.toJson(includePassword: false)),
      );

      return userModel;
    } on AppAuthException {
      rethrow;
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  Future<UserModel> _loginLegacy(String userId, String password) async {
    try {
      final response = await authRemoteDataSource.getUserByUserId(userId);

      if (response == null) {
        throw UserNotFoundException();
      }

      if (response['password'] != password) {
        throw InvalidPasswordException();
      }

      final status = response['status']?.toString().toLowerCase();
      final isActive = response['is_active'];
      if (status == 'inactive' || isActive == false) {
        throw AccountInactiveException();
      }

      final userModel = UserModel.fromJson(response);

      // Store logged-in user locally WITHOUT password
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userKey,
        jsonEncode(userModel.toJson(includePassword: false)),
      );

      return userModel;
    } on AppAuthException {
      rethrow;
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      // 1. Revoke the shortcut token while Supabase session is active.
      try {
        await shortcutRepository.revokeAndDeleteToken();
      } catch (e, stackTrace) {
        AppLogger.error(
          'Shortcut token revocation failed during logout: $e\n$stackTrace',
        );
      } finally {
        // 2. Always clear the local shortcut token.
        try {
          await shortcutRepository.deleteToken();
        } catch (e, stackTrace) {
          AppLogger.error(
            'Failed to delete local shortcut token: $e\n$stackTrace',
          );
        }
      }
    } finally {
      // 3. Always clear the cached user and complete logout.
      await prefs.remove(_userKey);

      try {
        await authRemoteDataSource.signOut();
      } catch (e, stackTrace) {
        AppLogger.error('Error during Supabase Auth signOut: $e\n$stackTrace');
      }
    }
  }

  @override
  Stream<dynamic> get onAuthStateChange =>
      authRemoteDataSource.onAuthStateChange;

  bool _isSessionExpiredOrClose(dynamic session) {
    if (session == null) return true;
    try {
      if (session.isExpired == true) return true;
      final expiresAt = session.expiresAt;
      if (expiresAt != null && expiresAt is int) {
        final expiry = DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000);
        if (DateTime.now().add(const Duration(seconds: 60)).isAfter(expiry)) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  Future<UserModel?> _getCachedUser(
    SharedPreferences prefs, [
    String? expectedAuthId,
  ]) async {
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    try {
      final cached = UserModel.fromJson(
        jsonDecode(userJson) as Map<String, dynamic>,
      );
      if (expectedAuthId == null ||
          cached.authUserId.isEmpty ||
          cached.authUserId == expectedAuthId) {
        return cached;
      }
    } catch (e) {
      AppLogger.warning('Error reading cached user: $e');
    }
    return null;
  }

  @override
  Future<UserModel?> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();

    if (!AuthConfig.useSupabaseAuth) {
      final userJson = prefs.getString(_userKey);
      if (userJson == null) return null;

      final cachedMap = jsonDecode(userJson) as Map<String, dynamic>;
      final password = cachedMap['password'];
      if (password is String && password.isNotEmpty) {
        cachedMap['password'] = '';
        await prefs.setString(_userKey, jsonEncode(cachedMap));
      }

      return UserModel.fromJson(cachedMap);
    }

    final initialSession = authRemoteDataSource.currentSession;
    if (initialSession == null) return null;

    final authUserId = initialSession.user.id;
    final cachedUser = await _getCachedUser(prefs, authUserId);

    bool hasSameSession() {
      return authRemoteDataSource.currentSession?.user.id == authUserId;
    }

    UserModel? restoreCachedUser() {
      if (!hasSameSession()) return null;

      // Keep cached access tied to the restored Supabase account.
      if (cachedUser?.authUserId == authUserId) return cachedUser;

      throw NetworkException();
    }

    if (!hasSameSession()) return null;

    if (_isSessionExpiredOrClose(initialSession)) {
      try {
        await authRemoteDataSource.refreshSession().timeout(
          const Duration(seconds: 3),
        );
      } on AuthException catch (error) {
        const rejectedSessionCodes = {
          'refresh_token_not_found',
          'refresh_token_already_used',
          'session_not_found',
          'session_expired',
        };

        if (rejectedSessionCodes.contains(error.code)) {
          if (hasSameSession()) {
            await logout();
          }
          throw SessionExpiredException(
            'Your session has expired. Please log in again.',
          );
        }

        AppLogger.warning('Session refresh failed: ${error.message}');
        return restoreCachedUser();
      } catch (error) {
        AppLogger.warning('Session refresh could not complete: $error');
        return restoreCachedUser();
      }

      if (!hasSameSession()) return null;
      if (authRemoteDataSource.currentSession?.isExpired == true) {
        return restoreCachedUser();
      }
    }

    final profile = await (() async {
      try {
        return await authRemoteDataSource
            .getUserProfileByAuthId(authUserId)
            .timeout(const Duration(seconds: 3));
      } catch (error) {
        AppLogger.warning('Could not load the user profile: $error');
        return null;
      }
    })();

    if (!hasSameSession()) return null;
    if (profile == null) return restoreCachedUser();

    final status = profile['status']?.toString().toLowerCase();
    if (status == 'inactive' || profile['is_active'] == false) {
      await logout();
      throw AccountInactiveException();
    }

    final user = UserModel.fromJson(profile);
    await prefs.setString(
      _userKey,
      jsonEncode(user.toJson(includePassword: false)),
    );
    return user;
  }

  @override
  Future<bool> changePassword(
    String userId,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      return await authRemoteDataSource.changePassword(
        userId,
        oldPassword,
        newPassword,
      );
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  @override
  Future<UserModel> updateCurrency(String currencyCode) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) {
      throw ServerException('No logged-in user profile found.');
    }

    final current = UserModel.fromJson(
      jsonDecode(userJson) as Map<String, dynamic>,
    );
    final code = currencyCode.trim().toUpperCase();

    // Persist to Supabase if valid user ID is present
    if (current.id.isNotEmpty) {
      try {
        await authRemoteDataSource.updateUserCurrency(
          userId: current.id,
          currencyCode: code,
        );
      } catch (e) {
        AppLogger.error('Failed to sync currency to Supabase: $e');
        // Still update locally so offline / local preference persists
      }
    }

    final updated = current.copyWith(currencyCode: code);
    await prefs.setString(
      _userKey,
      jsonEncode(updated.toJson(includePassword: false)),
    );
    return updated;
  }

  @override
  Future<UserModel?> signInWithGoogle() async {
    try {
      final userModel = await authRemoteDataSource.signInWithGoogle();
      if (userModel != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _userKey,
          jsonEncode(userModel.toJson(includePassword: false)),
        );
      }
      return userModel;
    } on AppAuthException {
      rethrow;
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  @override
  Future<UserModel> completeGoogleRegistration({
    required String name,
    required String phone,
  }) async {
    try {
      final userModel = await authRemoteDataSource.completeGoogleRegistration(
        name: name,
        phone: phone,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userKey,
        jsonEncode(userModel.toJson(includePassword: false)),
      );
      return userModel;
    } on AppAuthException {
      rethrow;
    } on SocketException {
      throw NetworkException();
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('connection') ||
          errorStr.contains('network')) {
        throw NetworkException();
      }
      rethrow;
    }
  }

  @override
  Future<GoogleRegistrationInfo?> getGoogleRegistrationInfo() {
    return authRemoteDataSource.getGoogleRegistrationInfo();
  }
}
