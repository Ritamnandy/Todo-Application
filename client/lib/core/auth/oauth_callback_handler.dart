import 'package:client/core/errors/app_exception.dart';
import 'package:client/features/auth/models/auth_result.dart';
import 'package:client/features/auth/services/auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Native Google sign-in followed by backend ID-token verification.
class OAuthCallbackHandler {
  OAuthCallbackHandler({required this.authService});

  final AuthService authService;
  bool _processing = false;
  bool _initialized = false;

  Future<AuthResult> authenticateWithGoogle() async {
    if (_processing) {
      throw AppException(
        type: AppErrorType.googleAuthFailure,
        message: 'Google sign-in is already in progress.',
      );
    }
    _processing = true;
    try {
      final google = GoogleSignIn.instance;
      if (!_initialized) {
        await google.initialize(
          serverClientId:
              dotenv.env['GOOGLE_SERVER_CLIENT_ID']?.trim().isNotEmpty == true
              ? dotenv.env['GOOGLE_SERVER_CLIENT_ID']!.trim()
              : null,
        );
        _initialized = true;
      }
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw AppException(
          type: AppErrorType.googleAuthFailure,
          message: 'Google did not return an ID token. Check the Web client ID configuration.',
        );
      }
      return await authService.loginWithGoogleIdToken(idToken);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw AppException(
          type: AppErrorType.googleAuthFailure,
          message: 'Google sign-in was cancelled.',
        );
      }
      throw AppException(
        type: AppErrorType.googleAuthFailure,
        message: 'Google sign-in could not be completed. Please try again.',
      );
    } finally {
      _processing = false;
    }
  }
}
