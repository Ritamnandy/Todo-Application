import 'package:flutter/foundation.dart';
import 'package:client/core/errors/app_exception.dart';
import 'package:client/core/storage/secure_storage.dart';
import 'package:client/features/auth/models/user_model.dart';
import 'package:client/features/auth/services/auth_service.dart';

/// Profile state and business logic.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required this.authService, required this.secureStorage});

  final AuthService authService;
  final SecureStorage secureStorage;

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }

  /// Loads the profile of the currently authenticated user.
  Future<void> loadProfile() async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await authService.getMe();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Failed to load profile.');
    } finally {
      _setLoading(false);
    }
  }

  /// Signs the user out and clears all credentials.
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await authService.logout();
    } on AppException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Sign out failed.');
    } finally {
      _setLoading(false);
    }
  }
}
