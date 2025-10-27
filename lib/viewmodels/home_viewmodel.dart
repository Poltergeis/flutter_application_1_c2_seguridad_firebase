import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/sensitive_data_model.dart';

class HomeViewModel extends ChangeNotifier {
  final StorageService storageService;

  SensitiveDataModel? _sensitiveData;
  bool _isLoading = false;
  String? _fcmToken;

  HomeViewModel({required this.storageService}) {
    _loadData();
  }

  SensitiveDataModel? get sensitiveData => _sensitiveData;
  bool get isLoading => _isLoading;
  String? get fcmToken => _fcmToken;

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _sensitiveData = await storageService.getSensitiveData();
      _fcmToken = storageService.getFCMToken();
    } catch (e) {
      print('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> manualWipeData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await storageService.wipeAllSensitiveData();
      _sensitiveData = null;
    } catch (e) {
      print('Error wiping data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await _loadData();
  }
}