import 'package:client/core/constants/app_constants.dart';

/// Centralized API endpoint definitions.
///
/// The base URL is loaded from `client/.env` by `main()`.
class ApiEndpoints {
  ApiEndpoints._();

  /// Base URL of the Node.js + TypeScript backend.
  static String get baseUrl => AppConstants.defaultBaseUrl;

  // -------------------------------------------------------------------------
  // Authentication
  // -------------------------------------------------------------------------
  static const String register = '/api/v1/auth/register';
  static const String resendOtp = '/api/v1/auth/resend-otp';
  static const String verifyEmail = '/api/v1/auth/verify';
  static const String login = '/api/v1/auth/login';
  static const String google = '/api/v1/auth/google';
  static const String forgotPassword = '/api/v1/auth/forgot-password';
  static const String resetPassword = '/api/v1/auth/reset-password';
  static const String refresh = '/api/v1/auth/refreshtoken';
  static const String logout = '/api/v1/auth/logout';
  static const String me = '/api/v1/users/me';
  static const String updateProfile = '/api/v1/users/me';
  static const String uploadProfileImage = '/api/v1/users/me/profile-image';

  // -------------------------------------------------------------------------
  // Todos
  // -------------------------------------------------------------------------
  static const String todos = '/api/v1/todos';
  static const String allTodos = '/api/v1/todos/all';
  static String todoDetail(String id) => '/api/v1/todos/$id';

  // -------------------------------------------------------------------------
  // AI Assistant
  // -------------------------------------------------------------------------
  static const String aiChat = '/api/v1/ai/chat';
}
