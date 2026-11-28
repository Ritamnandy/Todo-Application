import 'package:flutter_test/flutter_test.dart';
import 'package:client/core/oauth/oauth_callback_handler.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/models/auth_result.dart';
import 'package:client/features/auth/models/user_model.dart';
import 'package:client/features/auth/providers/auth_provider.dart';

import 'fakes/fake_auth_service.dart';

final _kUser = UserModel(
  id: 'user-1',
  fullName: 'Test User',
  email: 'test@example.com',
);

final _kAuthResult = AuthResult(
  user: _kUser,
  accessToken: 'access-token-1',
  refreshToken: 'refresh-token-1',
);

void main() {
  group('AuthProvider', () {
    late SecureStorage storage;
    late FakeAuthService service;
    late _FakeOAuthCallbackHandler oauthHandler;
    late AuthProvider provider;

    setUp(() {
      storage = SecureStorage(InMemorySecureStorageBackend());
      service = FakeAuthService(secureStorage: storage);
      oauthHandler = _FakeOAuthCallbackHandler(authService: service);
      provider = AuthProvider(
        authService: service,
        secureStorage: storage,
        oauthCallbackHandler: oauthHandler,
      );
    });

    test('init with no stored tokens is unauthenticated', () async {
      await provider.init();

      expect(provider.isInitialized, isTrue);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.status, AuthStatus.unauthenticated);
      expect(provider.error, isNull);
    });

    test('init with valid stored tokens authenticates via /me', () async {
      await storage.writeAccessToken('access-token-1');
      await storage.writeRefreshToken('refresh-token-1');
      service.mockGetMe = () async => _kUser;

      await provider.init();

      expect(provider.isAuthenticated, isTrue);
      expect(provider.user, _kUser);
      expect(provider.status, AuthStatus.authenticated);
    });

    test(
      'init with invalid stored session falls back to unauthenticated',
      () async {
        await storage.writeAccessToken('stale-token');
        await storage.writeRefreshToken('stale-refresh');
        service.meException = const AppException(
          type: AppErrorType.unauthorized,
          message: 'Session expired',
        );

        await provider.init();

        expect(provider.isAuthenticated, isFalse);
        expect(await storage.readAccessToken(), isNull);
      },
    );

    test('login success authenticates and persists tokens', () async {
      service.mockLogin = () async => _kAuthResult;

      await provider.login(email: 'test@example.com', password: 'password123');

      expect(provider.isAuthenticated, isTrue);
      expect(provider.user, _kUser);
      expect(await storage.readAccessToken(), 'access-token-1');
      expect(await storage.readRefreshToken(), 'refresh-token-1');
      expect(provider.error, isNull);
    });

    test('login failure sets error and stays unauthenticated', () async {
      service.loginException = const AppException(
        type: AppErrorType.validation,
        message: 'Invalid credentials',
      );

      await provider.login(email: 'test@example.com', password: 'wrong');

      expect(provider.isAuthenticated, isFalse);
      expect(provider.status, AuthStatus.error);
      expect(provider.error, 'Invalid credentials');
    });
    test('google login obtains ID token then authenticates', () async {
      oauthHandler.result = _kAuthResult;

      await provider.loginWithGoogle();

      expect(provider.isAuthenticated, isTrue);
    });

    test('google login failure sets error', () async {
      oauthHandler.exception = const AppException(
        type: AppErrorType.googleAuthFailure,
        message: 'Google sign-in cancelled',
      );

      await provider.loginWithGoogle();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.error, 'Google sign-in cancelled');
    });

    test('forgot password sets reset email sent flag', () async {
      await provider.forgotPassword(email: 'test@example.com');

      expect(provider.isResetEmailSent, isTrue);
      expect(provider.error, isNull);
    });

    test('forgot password failure sets error', () async {
      service.mockForgotPassword = () async {
        throw const AppException(
          type: AppErrorType.server,
          message: 'Send failed',
        );
      };

      await provider.forgotPassword(email: 'test@example.com');

      expect(provider.isResetEmailSent, isFalse);
      expect(provider.error, 'Send failed');
    });

    test('reset password success sets reset flag', () async {
      service.mockResetPassword = () async {};

      await provider.resetPassword(
        token: 'reset-token',
        password: 'newPassword123',
      );

      expect(provider.isPasswordReset, isTrue);
    });

    test('refresh token success updates access token', () async {
      service.mockRefreshToken = () async => AuthResult(
        user: _kUser,
        accessToken: 'access-token-2',
        refreshToken: 'refresh-token-2',
      );

      await provider.refreshToken();

      expect(provider.isAuthenticated, isTrue);
      expect(await storage.readAccessToken(), 'access-token-2');
    });

    test('logout clears session and credentials', () async {
      service.mockLogin = () async => _kAuthResult;
      await provider.login(email: 'test@example.com', password: 'password123');
      expect(provider.isAuthenticated, isTrue);

      await provider.logout();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.user, isNull);
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });

    test('handleAuthFailure logs out the user', () async {
      service.mockLogin = () async => _kAuthResult;
      await provider.login(email: 'test@example.com', password: 'password123');

      await provider.handleAuthFailure();

      expect(provider.isAuthenticated, isFalse);
    });

    test('register sends OTP and verification authenticates', () async {
      service.mockRegister = () async {};

      await provider.register(
        fullName: 'Test User',
        email: 'test@example.com',
        password: 'password123',
      );

      expect(provider.isAuthenticated, isFalse);
      expect(provider.pendingVerificationEmail, 'test@example.com');

      service.mockVerifyEmail = () async => _kAuthResult;
      await provider.verifyEmail(email: 'test@example.com', otp: '123456');

      expect(provider.isAuthenticated, isTrue);
      expect(provider.pendingVerificationEmail, isNull);
    });
  });
}

class _FakeOAuthCallbackHandler extends OAuthCallbackHandler {
  _FakeOAuthCallbackHandler({required super.authService});

  AuthResult? result;
  AppException? exception;

  @override
  Future<AuthResult> authenticateWithGoogle() async {
    if (exception != null) throw exception!;
    return result ?? _kAuthResult;
  }
}
