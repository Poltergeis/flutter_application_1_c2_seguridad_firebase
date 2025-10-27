import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/sensitive_data_model.dart';
import '../services/storage_service.dart';
import '../services/firebase_service.dart';

class AuthViewModel extends ChangeNotifier {
  final StorageService storageService;
  final FirebaseService firebaseService;

  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isAuthenticated = false;
  String? _errorMessage;

  AuthViewModel({
    required this.storageService,
    required this.firebaseService,
  }) {
    _checkAuthStatus();
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isAuthenticated = storageService.isAuthenticated();
      
      if (_isAuthenticated) {
        final email = storageService.getUserEmail();
        final name = storageService.getUserName();
        final sensitiveData = await storageService.getSensitiveData();

        if (email != null && name != null && sensitiveData != null) {
          _currentUser = UserModel(
            id: sensitiveData.userId,
            email: email,
            name: name,
            accessToken: sensitiveData.accessToken,
          );
        } else {
          _isAuthenticated = false;
          await storageService.setAuthenticated(false);
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (email.isNotEmpty && password.isNotEmpty) {
        final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
        final accessToken = 'access_token_${DateTime.now().millisecondsSinceEpoch}';
        final refreshToken = 'refresh_token_${DateTime.now().millisecondsSinceEpoch}';

        final sensitiveData = SensitiveDataModel(
          userId: userId,
          accessToken: accessToken,
          refreshToken: refreshToken,
          additionalData: {
            'loginTime': DateTime.now().toIso8601String(),
            'deviceInfo': 'Flutter Device',
          },
        );

        await storageService.saveSensitiveData(sensitiveData);
        await storageService.saveUserInfo(email, email.split('@')[0]);
        await storageService.setAuthenticated(true);

        _currentUser = UserModel(
          id: userId,
          email: email,
          name: email.split('@')[0],
          accessToken: accessToken,
        );

        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Email y contrasena son requeridos';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al iniciar sesion: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await storageService.logout();
      _currentUser = null;
      _isAuthenticated = false;
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}