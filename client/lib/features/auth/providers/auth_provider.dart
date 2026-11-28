import 'package:flutter/foundation.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/oauth/oauth_callback_handler.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/models/user_model.dart';
import 'package:client/features/auth/services/auth_service.dart';

/// Authentication state and business logic.
///
/// States managed: initial → loading → authenticated | unauthenticated | error.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required this.secureStorage,
    OAuthCallbackHandler? oauthCallbackHandler,
  }) : authService = authService,
       oauthCallbackHandler =
           oauthCallbackHandler ??
           OAuthCallbackHandler(authService: authService);

  final AuthService authService;
  final SecureStorage secureStorage;
  final OAuthCallbackHandler oauthCallbackHandler;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _accessToken;
  String? _error;
  String? _pendingVerificationEmail;
  bool _isLoading = false;
  bool _isInitialized = false;

  // Password reset flow flags
  bool _isResetEmailSent = false;
  bool _isPasswordReset = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get accessToken => _accessToken;
  String? get error => _error;
  String? get pendingVerificationEmail => _pendingVerificationEmail;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;
  bool get isResetEmailSent => _isResetEmailSent;
  bool get isPasswordReset => _isPasswordReset;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    if (message != null) _status = AuthStatus.error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  /// Restores authentication state from secure storage (called on app start).
  Future<void> init() async {
    _setLoading(true);
    _clearError();

    _accessToken = await secureStorage.readAccessToken();
    final refreshToken = await secureStorage.readRefreshToken();

    if (_accessToken != null &&
        _accessToken!.isNotEmpty &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      try {
        _user = await authService.getMe();
        _status = AuthStatus.authenticated;
      } catch (_) {
        // Stale or invalid session — clear and stay unauthenticated.
        await logout(clearOnly: true);
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }

    _isInitialized = true;
    _setLoading(false);
  }

  /// Email/password login.
  Future<void> login({
    required String email,
    required String password,
    bool rememberEmail = false,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await authService.login(email: email, password: password);
      _accessToken = result.accessToken;
      _user = result.user;
      _status = AuthStatus.authenticated;

      if (rememberEmail) {
        await secureStorage.saveRememberedEmail(email);
      } else {
        await secureStorage.deleteRememberedEmail();
      }

      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('An unexpected error occurred during login.');
    } finally {
      _setLoading(false);
    }
  }

  /// Email/password registration.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      await authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      _pendingVerificationEmail = email;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('An unexpected error occurred during registration.');
    } finally {
      _setLoading(false);
    }
  }

  /// Verifies the sign-up OTP and establishes the new account session.
  Future<void> verifyEmail({required String email, required String otp}) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await authService.verifyEmail(email: email, otp: otp);
      _accessToken = result.accessToken;
      _user = result.user;
      _pendingVerificationEmail = null;
      _status = AuthStatus.authenticated;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Email verification failed.');
    } finally {
      _setLoading(false);
    }
  }

  /// Resends the sign-up verification OTP.
  Future<void> resendVerificationOtp() async {
    final email = _pendingVerificationEmail;
    if (email == null || email.isEmpty) {
      _setError('No pending email verification.');
      return;
    }
    await authService.resendOtp(email: email);
  }

  /// Starts the backend-authorized Google flow through the native auth tab.
  Future<void> loginWithGoogle() async {
    if (_isLoading) return;
    _setLoading(true);
    _clearError();
    try {
      final result = await oauthCallbackHandler.authenticateWithGoogle();
      _accessToken = result.accessToken;
      _user = result.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Google authentication failed.');
    } finally {
      _setLoading(false);
    }
  }

  /// Requests a password reset email.
  Future<void> forgotPassword({required String email}) async {
    _setLoading(true);
    _clearError();
    _isResetEmailSent = false;
    notifyListeners();
    try {
      await authService.forgotPassword(email: email);
      _isResetEmailSent = true;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to send password reset request.');
    } finally {
      _setLoading(false);
    }
  }

  /// Resets the password after a reset request.
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    _isPasswordReset = false;
    notifyListeners();
    try {
      await authService.resetPassword(token: token, password: password);
      _isPasswordReset = true;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to reset password.');
    } finally {
      _setLoading(false);
    }
  }

  /// Uploads a profile image and updates the signed-in user's avatar.
  Future<UserModel> uploadProfileImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final updatedUser = await authService.uploadProfileImage(
      bytes: bytes,
      fileName: fileName,
    );
    _user = updatedUser;
    notifyListeners();
    return updatedUser;
  }

  /// Updates the signed-in user's name.
  Future<UserModel> updateProfile({required String fullName}) async {
    final updatedUser = await authService.updateProfile(fullName: fullName);
    _user = updatedUser;
    notifyListeners();
    return updatedUser;
  }

  /// Refreshes the access token using the stored refresh token.
  Future<void> refreshToken() async {
    _setLoading(true);
    try {
      final result = await authService.refreshToken();
      _accessToken = result.accessToken;
      _user = result.user.id.isEmpty ? await authService.getMe() : result.user;
      _status = AuthStatus.authenticated;
      notifyListeners();
    } on AppException catch (e) {
      _setError(e.message);
      await logout();
    } catch (_) {
      await logout();
    } finally {
      _setLoading(false);
    }
  }

  /// Signs the user out and clears all local credentials.
  Future<void> logout({bool clearOnly = false}) async {
    if (!clearOnly) {
      try {
        await authService.logout();
      } catch (_) {
        // Local cleanup proceeds regardless of network errors.
      }
    }
    await secureStorage.clearAll();
    _user = null;
    _accessToken = null;
    _pendingVerificationEmail = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    _isResetEmailSent = false;
    _isPasswordReset = false;
    notifyListeners();
  }

  /// Called by [DioClient] when a 401 response cannot be recovered by
  /// refreshing the token. Forces a logout.
  Future<void> handleAuthFailure() async {
    await logout();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void resetResetFlow() {
    _isResetEmailSent = false;
    _isPasswordReset = false;
    notifyListeners();
  }
}

/// Authentication status values.
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }
