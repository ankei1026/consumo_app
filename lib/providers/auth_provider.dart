// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:consu_mo_app/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isAuthenticated = false;
  Map<String, dynamic>? _currentConsumer;
  
  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get currentConsumer => _currentConsumer;

  Future<void> checkAuthStatus() async {
    _isAuthenticated = await _apiService.isLoggedIn();
    if (_isAuthenticated) {
      final stored = await _apiService.getStoredConsumer();
      _currentConsumer = {
        'custcode': stored['custcode'],
        'name': stored['name'],
        'account_number': stored['account_number'],
        'meter_number': stored['meter_number'],
        'mobile_number': stored['mobile_number'],
        'address': stored['address'],
        'connection_type': stored['connection_type'],
      };
    }
    notifyListeners();
  }

  Future<bool> login(String meterNumber, String accountNumber) async {
    try {
      final consumer = await _apiService.login(
        meterNumber: meterNumber,
        accountNumber: accountNumber,
      );
      
      if (consumer != null) {
        _isAuthenticated = true;
        _currentConsumer = consumer;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _isAuthenticated = false;
    _currentConsumer = null;
    notifyListeners();
  }
  
  // Update profile method
  Future<bool> updateProfile({String? mobileNumber, String? address}) async {
    try {
      final updatedConsumer = await _apiService.updateProfile(
        mobileNumber: mobileNumber,
        address: address,
      );
      
      if (updatedConsumer != null) {
        _currentConsumer = updatedConsumer;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Update profile error: $e');
      return false;
    }
  }
}