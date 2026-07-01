import 'dart:async';

import 'package:flutter/material.dart';

import '../models/user.dart';
import 'storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({StorageService? storage}) : _storage = storage ?? StorageService.instance {
    _restoreSession();
  }

  final StorageService _storage;
  User? _user;
  bool _isLoading = true;
  int _unreadCount = 0;
  Timer? _pollTimer;

  User? get user => _user;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;

  Future<void> _restoreSession() async {
    try {
      final current = _storage.getCurrentUser();
      if (current != null && current.id.isNotEmpty) {
        _user = current;
        _unreadCount = _storage.unreadCount(current.id);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
      _startUnreadPolling();
    }
  }

  void _startUnreadPolling() {
    _pollTimer?.cancel();
    if (_user == null) return;
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      refreshUnread();
    });
  }

  void refreshUnread() {
    if (_user == null) return;
    _unreadCount = _storage.unreadCount(_user!.id);
    notifyListeners();
  }

  Future<({bool ok, String? error})> login(String email, String password) async {
    final result = _storage.login(email, password);
    if (result.ok && result.user != null) {
      _user = result.user;
      _storage.seedDefaultReminders(result.user!.id);
      _unreadCount = _storage.unreadCount(result.user!.id);
      notifyListeners();
      _startUnreadPolling();
      return (ok: true, error: null);
    }
    return (ok: false, error: result.error ?? 'Login failed');
  }

  Future<({bool ok, String? error})> register(String name, String email, String password) async {
    final result = _storage.register(name, email, password);
    if (result.ok && result.user != null) {
      _user = result.user;
      _storage.seedDefaultReminders(result.user!.id);
      _unreadCount = _storage.unreadCount(result.user!.id);
      notifyListeners();
      _startUnreadPolling();
      return (ok: true, error: null);
    }
    return (ok: false, error: result.error ?? 'Registration failed');
  }

  void logout() {
    _storage.logout();
    _user = null;
    _unreadCount = 0;
    _pollTimer?.cancel();
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? phone,
    int? age,
    double? weight,
    double? height,
  }) {
    if (_user == null) return;
    final updated = _storage.updateProfile(_user!.id, {
      'name': name,
      'phone': phone,
      'age': age,
      'weight': weight,
      'height': height,
    });
    if (updated != null) {
      _user = updated;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
