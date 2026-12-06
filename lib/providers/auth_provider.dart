import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/auth_models.dart';
import '../services/api_service_gymbrot.dart';

class AuthProvider with ChangeNotifier {
  UserDto? _currentUser;
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;
  bool _hasCompletedOnboarding = false;

  UserDto? get currentUser => _currentUser;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String get planTier => _dashboardData?['user']?['plan_tier'] ?? 'free';

  AuthProvider() {
    _checkAuthStatus();
  }

  UserDto _mapBackendUserToDto(Map<String, dynamic> u, {bool onboarded = false}) {
    final level = (u['current_level'] as num?)?.toInt() ?? 1;
    final xp = (u['total_xp'] as num?)?.toInt() ?? 0;
    final fullName = (u['full_name'] as String?) ?? '';
    final parts = fullName.trim().split(' ');

    return UserDto(
      userId: u['id'].hashCode,
      email: (u['email'] as String?) ?? '',
      createdAt: DateTime.now(),
      currentXp: xp,
      currentLevel: LevelDto(
        levelId: level,
        name: 'Nivel $level',
        xpMin: (level - 1) * 500,
        xpMax: level * 500,
      ),
      firstName: parts.isNotEmpty ? parts.first : fullName,
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : null,
      nickname: fullName,
      hasCompletedOnboarding: onboarded,
    );
  }

  Future<void> _checkAuthStatus() async {
    _setLoading(true);
    try {
      final token = await ApiServiceGymbrot.getToken();
      if (token == null) {
        _isAuthenticated = false;
        _currentUser = null;
        return;
      }

      final dash = await ApiServiceGymbrot.getTodayDashboard();
      _dashboardData = dash;
      final userMap = dash['user'] as Map<String, dynamic>;
      final targetCal = dash['goals']?['target_calories_in'];
      _hasCompletedOnboarding = targetCal != null;
      _currentUser = _mapBackendUserToDto(
        userMap,
        onboarded: _hasCompletedOnboarding,
      );
      _isAuthenticated = true;
      _errorMessage = null;
    } catch (_) {
      await ApiServiceGymbrot.clearToken();
      _isAuthenticated = false;
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<bool> registerWithTerms({
    required String email,
    required String password,
    required String fullName,
    required bool acceptedTerms,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final res = await ApiServiceGymbrot.register(
        email: email,
        password: password,
        fullName: fullName,
        acceptedTerms: acceptedTerms,
      );
      final userMap = res['user'] as Map<String, dynamic>;
      _hasCompletedOnboarding = false;
      _currentUser = _mapBackendUserToDto(userMap, onboarded: false);
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(LoginRequest request,
      {void Function(String?)? onError}) async {
    _setLoading(true);
    _setError(null);

    try {
      await ApiServiceGymbrot.login(
        email: request.email,
        password: request.password,
      );

      final dash = await ApiServiceGymbrot.getTodayDashboard();
      _dashboardData = dash;
      final userMap = dash['user'] as Map<String, dynamic>;
      final targetCal = dash['goals']?['target_calories_in'];
      _hasCompletedOnboarding = targetCal != null;
      _currentUser = _mapBackendUserToDto(
        userMap,
        onboarded: _hasCompletedOnboarding,
      );
      _isAuthenticated = true;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      final cleanMsg = e.toString().replaceFirst('Exception: ', '');
      _setError(cleanMsg);
      if (onError != null) onError(cleanMsg);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshUser() async {
    if (!_isAuthenticated) return;
    try {
      final dash = await ApiServiceGymbrot.getTodayDashboard();
      _dashboardData = dash;
      final userMap = dash['user'] as Map<String, dynamic>;
      final targetCal = dash['goals']?['target_calories_in'];
      _hasCompletedOnboarding = targetCal != null;
      _currentUser = _mapBackendUserToDto(
        userMap,
        onboarded: _hasCompletedOnboarding,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error refrescando dashboard/usuario: $e');
    }
  }

  void markOnboardingComplete() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await ApiServiceGymbrot.clearToken();
    } finally {
      _currentUser = null;
      _dashboardData = null;
      _isAuthenticated = false;
      _hasCompletedOnboarding = false;
      _setError(null);
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<bool> deleteAccount() async {
    _setLoading(true);
    try {
      await ApiServiceGymbrot.deleteAccount();
      _currentUser = null;
      _dashboardData = null;
      _isAuthenticated = false;
      _hasCompletedOnboarding = false;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}