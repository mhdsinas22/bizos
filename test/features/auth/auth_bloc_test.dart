import 'package:flutter_test/flutter_test.dart';
import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/domain/entities/google_registration_info.dart';
import 'package:bizos/features/auth/domain/repositories/auth_repository.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_state.dart';
import 'package:bizos/features/notifications/domain/repositories/notification_repository.dart';
import 'package:bizos/features/notifications/domain/usecases/save_fcm_token.dart';
import 'package:bizos/features/shortcut/domain/entities/shortcut_setup_entity.dart';
import 'package:bizos/features/shortcut/domain/repositories/shortcut_repository.dart';

class MockNotificationRepository implements NotificationRepository {
  String? lastSavedUserId;

  @override
  Future<void> saveFcmToken(String userId) async {
    lastSavedUserId = userId;
  }
}

class MockAuthRepository implements AuthRepository {
  String? lastLoginEmail;
  String? lastLoginPassword;
  UserModel? mockUser;
  AppAuthException? loginException;
  UserModel? mockCheckAuthUser;
  bool logoutCalled = false;
  bool changePasswordResult = true;
  UserModel? mockGoogleUser;
  GoogleRegistrationInfo? mockGoogleRegistrationInfo;
  UserModel? mockRegisteredGoogleUser;
  UserModel? mockRegisteredEmailUser;
  String? lastRegisteredName;
  String? lastRegisteredEmail;
  String? lastRegisteredPassword;
  String? lastRegisteredPhone;

  @override
  Stream<dynamic> get onAuthStateChange => const Stream.empty();

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    lastRegisteredName = name;
    lastRegisteredEmail = email;
    lastRegisteredPhone = phone;
    lastRegisteredPassword = password;
    if (loginException != null) {
      throw loginException!;
    }
    return mockRegisteredEmailUser ??
        UserModel(
          id: 'new-email-user-id-888',
          name: name,
          email: email,
          phone: phone,
          role: 'owner',
          ownerId: 'new-email-user-id-888',
          authUserId: 'email-auth-uid-888',
          currencyCode: 'INR',
        );
  }

  @override
  Future<UserModel> login(String email, String password) async {
    lastLoginEmail = email;
    lastLoginPassword = password;
    if (loginException != null) {
      throw loginException!;
    }
    return mockUser ??
        UserModel(
          id: 'test-app-user-id-777', // public.users.id
          email: email,
          name: 'Owner User',
          role: 'owner',
          ownerId: 'test-app-user-id-777',
          authUserId: 'auth-user-id-999',
        );
  }

  @override
  Future<UserModel?> checkAuthStatus() async {
    return mockCheckAuthUser;
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }

  @override
  Future<bool> changePassword(
    String userId,
    String oldPassword,
    String newPassword,
  ) async {
    return changePasswordResult;
  }

  @override
  Future<UserModel> updateCurrency(String currencyCode) async {
    return (mockUser ??
            UserModel(
              id: 'test-user',
              email: 'test@example.com',
              currencyCode: currencyCode,
            ))
        .copyWith(currencyCode: currencyCode);
  }

  @override
  Future<UserModel?> signInWithGoogle() async {
    if (loginException != null) {
      throw loginException!;
    }
    return mockGoogleUser;
  }

  @override
  Future<GoogleRegistrationInfo?> getGoogleRegistrationInfo() async {
    return mockGoogleRegistrationInfo;
  }

  @override
  Future<UserModel> completeGoogleRegistration({
    required String name,
    required String phone,
  }) async {
    if (loginException != null) {
      throw loginException!;
    }
    lastRegisteredName = name;
    lastRegisteredPhone = phone;
    return mockRegisteredGoogleUser ??
        UserModel(
          id: 'new-google-user-id',
          name: name,
          email: mockGoogleRegistrationInfo?.email ?? 'newuser@gmail.com',
          phone: phone,
          role: 'owner',
          authUserId:
              mockGoogleRegistrationInfo?.authUserId ?? 'google-auth-uid-1',
          currencyCode: 'INR',
        );
  }
}

class _TestMockShortcutRepository implements ShortcutRepository {
  @override
  Future<void> deleteToken() async {}
  @override
  Future<ShortcutSetupEntity> getShortcutSetupStatus() async =>
      const ShortcutSetupEntity();
  @override
  Future<String?> getToken() async => null;
  @override
  Future<bool> openAppleShortcuts(String url) async => true;
  @override
  Future<bool> openIosSettings() async => true;
  @override
  Future<Map<String, dynamic>> pairShortCut({
    required String deviceName,
  }) async => {};
  @override
  Future<void> provisionShortcutToken({required String deviceName}) async {}
  @override
  Future<void> resetShortcutSetupProgress() async {}
  @override
  Future<void> revokeAndDeleteToken() async {}
  @override
  Future<void> saveShortcutSetupProgress(ShortcutSetupEntity status) async {}
  @override
  Future<void> saveToken(String token) async {}
  @override
  Future<void> verifyPairingCode({required String code}) async {}
}

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockNotificationRepository mockNotificationRepo;
  late SaveFcmToken saveFcmToken;
  late AuthBloc authBloc;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockNotificationRepo = MockNotificationRepository();
    saveFcmToken = SaveFcmToken(mockNotificationRepo);
    authBloc = AuthBloc(
      authRepo: mockAuthRepo,
      saveFcmTokenUsecase: saveFcmToken,
      shortcutRepository: _TestMockShortcutRepository(),
    );
  });

  tearDown(() {
    authBloc.close();
  });

  group('AuthBloc Migration and Security Tests', () {
    test(
      'LoginRequested successfully authenticates and preserves public.users.id for FCM token',
      () async {
        final user = UserModel(
          id: 'public-user-uuid-123', // Business ID
          email: 'owner@voryn.com',
          name: 'Owner Alice',
          role: 'owner',
          ownerId: 'public-user-uuid-123',
          authUserId: 'supabase-auth-uuid-456', // Auth ID
        );
        mockAuthRepo.mockUser = user;

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          LoginRequested(email: 'owner@voryn.com', password: 'mypassword'),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthAuthenticated>());
        final authenticated = states[1] as AuthAuthenticated;
        expect(authenticated.user.id, equals('public-user-uuid-123'));
        expect(authenticated.user.authUserId, equals('supabase-auth-uuid-456'));

        // CRITICAL CHECK: FCM token must be saved with public.users.id, NEVER auth.users.id
        expect(
          mockNotificationRepo.lastSavedUserId,
          equals('public-user-uuid-123'),
        );
      },
    );

    test(
      'LoginRequested emits AuthError with isContactOwnerRequired true on UserNotFoundException',
      () async {
        mockAuthRepo.loginException = UserNotFoundException(
          'User account not found',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          LoginRequested(email: 'unknown@voryn.com', password: 'password'),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthError>());
        final error = states[1] as AuthError;
        expect(error.isContactOwnerRequired, isTrue);
      },
    );

    test(
      'LoginRequested emits AuthError with isContactOwnerRequired true on AccountInactiveException',
      () async {
        mockAuthRepo.loginException = AccountInactiveException();

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          LoginRequested(email: 'inactive@voryn.com', password: 'password'),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[1], isA<AuthError>());
        final error = states[1] as AuthError;
        expect(error.isContactOwnerRequired, isTrue);
      },
    );

    test(
      'LoginRequested emits AuthError with isContactOwnerRequired false on InvalidCredentialsException',
      () async {
        mockAuthRepo.loginException = InvalidCredentialsException(
          'Invalid email or password.',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          LoginRequested(email: 'owner@voryn.com', password: 'wrongpassword'),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[1], isA<AuthError>());
        final error = states[1] as AuthError;
        expect(error.isContactOwnerRequired, isFalse);
      },
    );

    test(
      'CheckAuthStatus emits AuthAuthenticated when valid session exists',
      () async {
        mockAuthRepo.mockCheckAuthUser = UserModel(
          id: 'u-persisted-1',
          email: 'saved@voryn.com',
          authUserId: 'auth-uid-1',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(CheckAuthStatus());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.last, isA<AuthAuthenticated>());
        expect(states.last.user?.id, equals('u-persisted-1'));
      },
    );

    test(
      'CheckAuthStatus emits AuthUnauthenticated when session is missing or expired',
      () async {
        mockAuthRepo.mockCheckAuthUser = null;

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(CheckAuthStatus());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.last, isA<AuthUnauthenticated>());
      },
    );

    test(
      'LogoutRequested executes logout and emits AuthUnauthenticated',
      () async {
        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(LogoutRequested());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthUnauthenticated>());
        expect(mockAuthRepo.logoutCalled, isTrue);
      },
    );

    test(
      'ChangePasswordEvent changes password, logs out, and emits AuthUnauthenticated',
      () async {
        // First put user in authenticated state
        mockAuthRepo.mockCheckAuthUser = UserModel(
          id: 'user-001',
          email: 'user@voryn.com',
        );
        authBloc.add(CheckAuthStatus());
        await Future.delayed(const Duration(milliseconds: 50));

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          ChangePasswordEvent(
            oldPassword: 'old_pass',
            newPassword: 'new_secure_pass',
          ),
        );

        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.any((s) => s is AuthUnauthenticated), isTrue);
        expect(mockAuthRepo.logoutCalled, isTrue);
      },
    );

    test(
      'GoogleSignInRequested logs in existing Google user immediately and saves FCM token',
      () async {
        mockAuthRepo.mockGoogleUser = UserModel(
          id: 'existing-google-user-123',
          name: 'Existing Google Owner',
          email: 'existing@gmail.com',
          phone: '9876543210',
          role: 'owner',
          authUserId: 'google-auth-uuid-123',
          currencyCode: 'INR',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(GoogleSignInRequested());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthAuthenticated>());
        final authState = states[1] as AuthAuthenticated;
        expect(authState.user.id, equals('existing-google-user-123'));
        expect(
          mockNotificationRepo.lastSavedUserId,
          equals('existing-google-user-123'),
        );
      },
    );

    test(
      'GoogleSignInRequested emits GoogleRegistrationRequired for new Google user',
      () async {
        mockAuthRepo.mockGoogleUser = null;
        mockAuthRepo.mockGoogleRegistrationInfo = const GoogleRegistrationInfo(
          authUserId: 'new-google-auth-uuid-999',
          email: 'newowner@gmail.com',
          suggestedName: 'New Google User',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(GoogleSignInRequested());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<GoogleRegistrationRequired>());
        final regState = states[1] as GoogleRegistrationRequired;
        expect(regState.authUserId, equals('new-google-auth-uuid-999'));
        expect(regState.email, equals('newowner@gmail.com'));
        expect(regState.suggestedName, equals('New Google User'));
      },
    );

    test(
      'CompleteGoogleRegistrationRequested creates profile, emits AuthAuthenticated, and saves FCM token',
      () async {
        mockAuthRepo.mockGoogleRegistrationInfo = const GoogleRegistrationInfo(
          authUserId: 'new-google-auth-uuid-999',
          email: 'newowner@gmail.com',
          suggestedName: 'New Google User',
        );

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          CompleteGoogleRegistrationRequested(
            name: 'Confirmed Name',
            phone: '+91 9876543210',
          ),
        );
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthAuthenticated>());
        final authState = states[1] as AuthAuthenticated;
        expect(authState.user.name, equals('Confirmed Name'));
        expect(authState.user.phone, equals('+91 9876543210'));
        expect(authState.user.role, equals('owner'));
        expect(
          mockNotificationRepo.lastSavedUserId,
          equals('new-google-user-id'),
        );
      },
    );

    test(
      'RegisterRequested creates email/password account, emits AuthAuthenticated, and saves FCM token',
      () async {
        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          RegisterRequested(
            name: '  Priya Nair  ',
            email: '  Priya.Nair@Voryn.com  ',
            phone: '  +91 9876543210  ',
            password: 'securePassword123',
          ),
        );
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthAuthenticated>());
        final authState = states[1] as AuthAuthenticated;
        expect(authState.user.id, equals('new-email-user-id-888'));
        expect(authState.user.name, equals('Priya Nair'));
        expect(authState.user.email, equals('priya.nair@voryn.com'));
        expect(authState.user.phone, equals('+91 9876543210'));
        expect(authState.user.role, equals('owner'));
        expect(authState.user.authUserId, equals('email-auth-uid-888'));
        expect(
          mockNotificationRepo.lastSavedUserId,
          equals('new-email-user-id-888'),
        );
      },
    );

    test(
      'RegisterRequested emits AuthError when EmailAlreadyInUseException is thrown',
      () async {
        mockAuthRepo.loginException = EmailAlreadyInUseException();

        final states = <AuthState>[];
        authBloc.stream.listen(states.add);

        authBloc.add(
          RegisterRequested(
            name: 'Priya Nair',
            email: 'existing@voryn.com',
            phone: '+91 9876543210',
            password: 'securePassword123',
          ),
        );
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states.length, equals(2));
        expect(states[0], isA<AuthLoading>());
        expect(states[1], isA<AuthError>());
        expect(
          states[1].errorMessage,
          equals('An account with this email may already exist.'),
        );
      },
    );
  });
}
