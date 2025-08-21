import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/api_response.dart';

/// Authentication service for JWT token management and user sessions
class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  
  User? _currentUser;
  String? _currentToken;
  
  /// Get current authenticated user
  User? get currentUser => _currentUser;
  
  /// Check if user is logged in
  bool get isLoggedIn => _currentToken != null && _currentUser != null;
  
  /// Get current JWT token
  Future<String?> getToken() async {
    if (_currentToken != null) return _currentToken;
    
    final prefs = await SharedPreferences.getInstance();
    _currentToken = prefs.getString(_tokenKey);
    return _currentToken;
  }
  
  /// Login with email and password
  Future<ApiResponse<User>> login(String email, String password) async {
    try {
      // TODO: Replace with actual API call to your Bagend backend
      // For now, simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock validation - replace with real API call
      if (email.isEmpty || password.isEmpty) {
        return ApiResponse.error('Email and password are required');
      }
      
      if (!email.contains('@')) {
        return ApiResponse.error('Please enter a valid email address');
      }
      
      if (password.length < 6) {
        return ApiResponse.error('Password must be at least 6 characters');
      }
      
      // TODO: Replace with actual API endpoint
      /*
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final userData = data['user'];
        
        await _storeAuthData(token, data['refreshToken'], userData);
        
        return ApiResponse.success(User.fromJson(userData));
      } else {
        final error = jsonDecode(response.body)['message'] ?? 'Login failed';
        return ApiResponse.error(error);
      }
      */
      
      // Mock successful login for development
      final mockUser = User(
        id: '1',
        email: email,
        name: 'Demo User',
        points: 150,
      );
      
      final mockToken = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';
      await _storeAuthData(mockToken, 'mock_refresh_token', mockUser.toJson());
      
      if (kDebugMode) {
        print('Mock login successful for: $email');
      }
      
      return ApiResponse.success(mockUser);
      
    } catch (e) {
      return ApiResponse.error('Login failed: ${e.toString()}');
    }
  }
  
  /// Logout and clear stored data
  Future<void> logout() async {
    try {
      // TODO: Call backend logout endpoint if needed
      /*
      if (_currentToken != null) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $_currentToken',
            'Content-Type': 'application/json',
          },
        );
      }
      */
      
      await _clearAuthData();
      
      if (kDebugMode) {
        print('User logged out successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Logout error: $e');
      }
      // Still clear local data even if API call fails
      await _clearAuthData();
    }
  }
  
  /// Refresh JWT token using refresh token
  Future<ApiResponse<String>> refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString(_refreshTokenKey);
      
      if (refreshToken == null) {
        return ApiResponse.error('No refresh token available');
      }
      
      // TODO: Replace with actual refresh endpoint
      /*
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newToken = data['token'];
        
        await prefs.setString(_tokenKey, newToken);
        _currentToken = newToken;
        
        return ApiResponse.success(newToken);
      } else {
        await logout(); // Refresh failed, logout user
        return ApiResponse.error('Session expired. Please log in again.');
      }
      */
      
      // Mock refresh for development
      final newToken = 'refreshed_token_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(_tokenKey, newToken);
      _currentToken = newToken;
      
      return ApiResponse.success(newToken);
      
    } catch (e) {
      return ApiResponse.error('Token refresh failed: ${e.toString()}');
    }
  }
  
  /// Load user data from local storage on app start
  Future<bool> loadStoredUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      final userJson = prefs.getString(_userKey);
      
      if (token != null && userJson != null) {
        _currentToken = token;
        _currentUser = User.fromJson(jsonDecode(userJson));
        
        if (kDebugMode) {
          print('Loaded stored user: ${_currentUser?.email}');
        }
        
        return true;
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading stored user: $e');
      }
      return false;
    }
  }
  
  /// Store authentication data securely
  Future<void> _storeAuthData(String token, String? refreshToken, Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_tokenKey, token);
    if (refreshToken != null) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
    await prefs.setString(_userKey, jsonEncode(userData));
    
    _currentToken = token;
    _currentUser = User.fromJson(userData);
  }
  
  /// Clear all authentication data
  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
    
    _currentToken = null;
    _currentUser = null;
  }
} 