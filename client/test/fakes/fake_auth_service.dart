import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/models/auth_result.dart';
import 'package:client/features/auth/models/user_model.dart';
import 'package:client/features/auth/services/auth_service.dart';

const _kDefaultUser = UserModel(
  id: 'user-1',
  fullName: 'Test User',
  email: 'test@example.com',
);

const _kDefaultAuthResult = AuthResult(
  user: _kDefaultUser,
  accessToken: 'access-token-1',
  refreshToken: 'refresh-token-1',
);

/// Fake implementation of [AuthService] for unit tests.
class FakeAuthService extends AuthService {
  FakeAuthService({SecureStorage? secureStorage})
    : super(
        dioClient: DioClient(baseUrl: 'http://test.local'),
        secureStorage:
            secureStorage ?? SecureStorage(InMemorySecureStorageBackend()),
      );

  /// Canned responses. When null, defaults are used.
  Future<AuthResult> Function()? mockLogin;
  Future<void> Function()? mockRegister;
  Future<AuthResult> Function()? mockVerifyEmail;
  Future<void> Function()? mockForgotPassword;
  Future<void> Function()? mockResetPassword;
  Future<UserModel> Function()? mockGetMe;
  Future<AuthResult> Function()? mockRefreshToken;

  /// When set, the corresponding call throws this exception.
  AppException? loginException;
  AppException? registerException;
  AppException? meException;
  AppException? refreshException;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    if (loginException != null) throw loginException!;
    final result = mockLogin != null ? await mockLogin!() : _kDefaultAuthResult;
    await _saveTokens(result);
    return result;
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (registerException != null) throw registerException!;
    final callback = mockRegister;
    if (callback != null) return callback();
  }

  @override
  Future<AuthResult> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final callback = mockVerifyEmail;
    final result = callback != null ? await callback() : _kDefaultAuthResult;
    await _saveTokens(result);
    return result;
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    final callback = mockForgotPassword;
    if (callback != null) return callback();
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    final callback = mockResetPassword;
    if (callback != null) return callback();
  }

  @override
  Future<UserModel> getMe() async {
    if (meException != null) throw meException!;
    final callback = mockGetMe;
    return callback != null ? callback() : _kDefaultUser;
  }

  @override
  Future<AuthResult> refreshToken() async {
    if (refreshException != null) throw refreshException!;
    final callback = mockRefreshToken;
    final result = callback != null ? await callback() : _kDefaultAuthResult;
    await _saveTokens(result);
    return result;
  }

  @override
  Future<void> logout() => secureStorage.clearAll();

  Future<void> _saveTokens(AuthResult result) async {
    await secureStorage.writeAccessToken(result.accessToken);
    await secureStorage.writeRefreshToken(result.refreshToken);
  }
}
