import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensitive_data_model.dart';
import '../utils/constants.dart';

class StorageService {
  late SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveSensitiveData(SensitiveDataModel data) async {
    await _secureStorage.write(
      key: StorageKeys.accessToken,
      value: data.accessToken,
    );
    await _secureStorage.write(
      key: StorageKeys.refreshToken,
      value: data.refreshToken,
    );
    await _secureStorage.write(
      key: StorageKeys.userId,
      value: data.userId,
    );
    await _secureStorage.write(
      key: StorageKeys.sensitiveData,
      value: jsonEncode(data.additionalData),
    );
  }

  Future<SensitiveDataModel?> getSensitiveData() async {
    final accessToken = await _secureStorage.read(key: StorageKeys.accessToken);
    final refreshToken = await _secureStorage.read(key: StorageKeys.refreshToken);
    final userId = await _secureStorage.read(key: StorageKeys.userId);
    
    if (accessToken == null || refreshToken == null || userId == null) {
      return null;
    }

    final additionalDataStr = await _secureStorage.read(key: StorageKeys.sensitiveData);
    Map<String, dynamic> additionalData = {};
    if (additionalDataStr != null) {
      additionalData = jsonDecode(additionalDataStr);
    }

    return SensitiveDataModel(
      userId: userId,
      accessToken: accessToken,
      refreshToken: refreshToken,
      additionalData: additionalData,
    );
  }

  Future<void> saveUserInfo(String email, String name) async {
    await _prefs.setString(StorageKeys.userEmail, email);
    await _prefs.setString(StorageKeys.userName, name);
  }

  String? getUserEmail() {
    return _prefs.getString(StorageKeys.userEmail);
  }

  String? getUserName() {
    return _prefs.getString(StorageKeys.userName);
  }

  Future<void> setAuthenticated(bool value) async {
    await _prefs.setBool(StorageKeys.isAuthenticated, value);
  }

  bool isAuthenticated() {
    return _prefs.getBool(StorageKeys.isAuthenticated) ?? false;
  }

  Future<void> saveFCMToken(String token) async {
    await _prefs.setString(StorageKeys.fcmToken, token);
  }

  String? getFCMToken() {
    return _prefs.getString(StorageKeys.fcmToken);
  }

  Future<void> wipeAllSensitiveData() async {
    await _secureStorage.deleteAll();
    
    await _prefs.remove(StorageKeys.userEmail);
    await _prefs.remove(StorageKeys.userName);
    await _prefs.remove(StorageKeys.isAuthenticated);
    await _prefs.remove(StorageKeys.fcmToken);
    
    await _prefs.clear();
  }

  Future<void> logout() async {
    await wipeAllSensitiveData();
  }
}