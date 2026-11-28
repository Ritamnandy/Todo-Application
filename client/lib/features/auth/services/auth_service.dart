import 'dart:typed_data';

import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/network/api_endpoints.dart';
import 'package:client/core/network/dio_client.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/models/auth_result.dart';
import 'package:client/features/auth/models/user_model.dart';
import 'package:dio/dio.dart';

/// Authentication API service. All communication with the auth endpoints
/// happens here; screens and providers never call Dio directly.
class AuthService {
  AuthService({required this.dioClient, required this.secureStorage});

  final DioClient dioClient;
  final SecureStorage secureStorage;

  /// Signs in with email and password.
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await dioClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return _handleAuthResponse(response.data);
  }

  /// Registers a new account.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await dioClient.post(
      ApiEndpoints.register,
      data: {'fullName': fullName, 'email': email, 'password': password},
    );
  }

  /// Verifies a sign-up email using the emailed one-time password.
  Future<AuthResult> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final response = await dioClient.post(
      ApiEndpoints.verifyEmail,
      data: {'email': email, 'otp': otp},
    );
    return _handleAuthResponse(response.data);
  }

  /// Requests another email verification OTP.
  Future<void> resendOtp({required String email}) async {
    await dioClient.post(ApiEndpoints.resendOtp, data: {'email': email});
  }

  /// Sends a Google ID token to the backend for verification and app JWTs.
  Future<AuthResult> loginWithGoogleIdToken(String idToken) async {
    final response = await dioClient.post(
      ApiEndpoints.google,
      data: {'idToken': idToken},
    );
    return _handleAuthResponse(response.data);
  }

  /// Sends a password reset request for [email].
  Future<void> forgotPassword({required String email}) async {
    await dioClient.post(ApiEndpoints.forgotPassword, data: {'email': email});
  }

  /// Resets the password using the token sent in the reset link.
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await dioClient.post(
      ApiEndpoints.resetPassword,
      data: {'token': token, 'password': password},
    );
  }

  /// Fetches the profile of the currently authenticated user.
  Future<UserModel> getMe() async {
    final response = await dioClient.get(ApiEndpoints.me);
    return _parseUserResponse(response.data);
  }

  /// Updates the authenticated user's profile name.
  Future<UserModel> updateProfile({required String fullName}) async {
    final response = await dioClient.patch(
      ApiEndpoints.updateProfile,
      data: {'fullName': fullName},
    );
    return _parseUserResponse(response.data);
  }

  /// Uploads a new profile image and returns the updated user profile.
  Future<UserModel> uploadProfileImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final form = FormData.fromMap({
      'profileImage': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final response = await dioClient.post(
      ApiEndpoints.uploadProfileImage,
      data: form,
      options: Options(
        contentType: Headers.multipartFormDataContentType,
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    return _parseUserResponse(response.data);
  }

  /// Refreshes the access token using the stored refresh token.
  Future<AuthResult> refreshToken() async {
    final response = await dioClient.post(
      ApiEndpoints.refresh,
      data: {'refreshToken': await secureStorage.readRefreshToken()},
    );
    return _handleAuthResponse(response.data, requireUser: false);
  }

  /// Calls the logout endpoint and clears local credentials.
  Future<void> logout() async {
    try {
      await dioClient.delete(ApiEndpoints.logout);
    } catch (_) {
      // Ignore network errors — local cleanup still occurs.
    }
    await secureStorage.clearAll();
  }

  /// Reads the current access token from secure storage.
  Future<String?> get accessToken => secureStorage.readAccessToken();

  /// Persists tokens from an authentication response and returns it.
  Future<AuthResult> _handleAuthResponse(
    dynamic data, {
    bool requireUser = true,
  }) async {
    if (data is! Map) {
      throw AppException(
        type: AppErrorType.server,
        message: 'Invalid response from server.',
      );
    }
    final json = data.cast<String, dynamic>();
    final result = AuthResult.fromJson(json);
    if (result.accessToken.isEmpty ||
        result.refreshToken.isEmpty ||
        (requireUser &&
            (result.user.id.isEmpty || result.user.email.isEmpty))) {
      throw AppException(
        type: AppErrorType.server,
        message: 'Invalid response from server.',
      );
    }
    await secureStorage.writeAccessToken(result.accessToken);
    await secureStorage.writeRefreshToken(result.refreshToken);
    return result;
  }

  UserModel _parseUserResponse(dynamic data) {
    if (data is! Map) {
      throw const AppException(
        type: AppErrorType.server,
        message: 'Invalid profile response from server.',
      );
    }
    final responseJson = data.cast<String, dynamic>();
    final userJson = responseJson['data'] is Map
        ? (responseJson['data'] as Map).cast<String, dynamic>()
        : responseJson;
    final user = UserModel.fromJson(userJson);
    if (user.id.isEmpty || user.email.isEmpty) {
      throw const AppException(
        type: AppErrorType.server,
        message: 'Invalid profile response from server.',
      );
    }
    return user;
  }
}
