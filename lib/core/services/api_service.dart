import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/api_response.dart';
import 'auth_service.dart';

/// Base API service for all backend communication
class ApiService {
  static const String _baseUrl = 'https://droppin.shop/api';
  
  final AuthService _authService;
  
  ApiService(this._authService);
  
  /// GET request with authentication
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParams,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      final headers = await _getHeaders();
      
      if (kDebugMode) {
        print('API GET: $uri');
      }
      
      final response = await http.get(uri, headers: headers);
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  /// POST request with authentication
  Future<ApiResponse<T>> post<T>(
    String endpoint,
    Map<String, dynamic> data, {
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = await _getHeaders();
      
      if (kDebugMode) {
        print('API POST: $uri');
        print('Data: ${jsonEncode(data)}');
      }
      
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(data),
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  /// PUT request with authentication
  Future<ApiResponse<T>> put<T>(
    String endpoint,
    Map<String, dynamic> data, {
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = await _getHeaders();
      
      if (kDebugMode) {
        print('API PUT: $uri');
      }
      
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(data),
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  /// DELETE request with authentication
  Future<ApiResponse<void>> delete(String endpoint) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = await _getHeaders();
      
      if (kDebugMode) {
        print('API DELETE: $uri');
      }
      
      final response = await http.delete(uri, headers: headers);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error('Delete failed: ${response.statusCode}');
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }
  
  /// Build URI with base URL and query parameters
  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$_baseUrl$path');
    
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    
    return uri;
  }
  
  /// Get headers with authentication token
  Future<Map<String, String>> _getHeaders() async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    final token = await _authService.getToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }
  
  /// Handle HTTP response and convert to ApiResponse
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    if (kDebugMode) {
      print('API Response: ${response.statusCode}');
      print('Body: ${response.body}');
    }
    
    // Handle different status codes
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.body.isEmpty) {
          return ApiResponse.success(null);
        }
        
        try {
          final Map<String, dynamic> json = jsonDecode(response.body);
          
          if (fromJson != null) {
            final data = fromJson(json);
            return ApiResponse.success(data);
          } else {
            return ApiResponse.success(json as T);
          }
        } catch (e) {
          return ApiResponse.error('Failed to parse response: ${e.toString()}');
        }
        
      case 401:
        _authService.logout(); // Auto-logout on unauthorized
        return ApiResponse.error('Authentication failed. Please log in again.');
        
      case 403:
        return ApiResponse.error('Access forbidden.');
        
      case 404:
        return ApiResponse.error('Resource not found.');
        
      case 500:
        return ApiResponse.error('Server error. Please try again later.');
        
      default:
        try {
          final Map<String, dynamic> json = jsonDecode(response.body);
          final message = json['message'] ?? json['error'] ?? 'Unknown error';
          return ApiResponse.error(message);
        } catch (e) {
          return ApiResponse.error('HTTP ${response.statusCode}: ${response.reasonPhrase}');
        }
    }
  }
} 