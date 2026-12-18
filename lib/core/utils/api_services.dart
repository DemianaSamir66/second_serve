
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiConfig {
  ApiConfig._();

  // Production Backend URL
  static const String baseUrl =
      'https://tidy-lavender-scorpion-39.hostingersite.com';

  static const Duration timeout = Duration(seconds: 15);
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  // Validation errors: field name and its message
  final Map<String, String> fieldErrors;

  const ApiException(
      this.message, {
        this.statusCode,
        this.fieldErrors = const {},
      });

  @override
  String toString() => message;
}

class ApiServices {
  ApiServices._();

  // Customer Sign Up
  static Future<Map<String, dynamic>> signUpCustomer({
    required String userName,
    required String email,
    required String password,
    required String cPassword,
  }) {
    return _post('/auth', {
      'userName': userName,
      'email': email,
      'password': password,
      'cPassword': cPassword,
      'role': 'consumer',
    });
  }

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _post('/auth/login', {
      'email': email,
      'password': password,
    });
  }

  // Resend Email Confirmation
  static Future<Map<String, dynamic>> resendConfirm({
    required String email,
  }) {
    return _post('/auth/resendConfirm', {
      'email': email,
    });
  }

  // Forget Password
  static Future<Map<String, dynamic>> forgetPassword({
    required String email,
  }) {
    return _post('/auth/forget', {
      'email': email,
    });
  }

  // Reset Password
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
    required String cPassword,
  }) {
    final encodedToken = Uri.encodeComponent(token);

    return _post('/auth/reset/$encodedToken', {
      'newPassword': newPassword,
      'cPassword': cPassword,
    });
  }

  // Get Listings (Public API - Home Screen)
  static Future<Map<String, dynamic>> getListings() {
    return _getPublic('/listings');
  }

  // Notifications (Protected API)
  static Future<Map<String, dynamic>> getNotifications({
    required String token,
  }) {
    return _get('/notifications', token: token);
  }

  // Mark Notification as Read
  static Future<Map<String, dynamic>> markNotificationRead({
    required String token,
    required String id,
  }) {
    return _patch('/notifications/$id/read', token: token);
  }

  // Public GET request (No Token Required)
  static Future<Map<String, dynamic>> _getPublic(String path) async {
    try {
      final response = await http
          .get(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: {
          'Accept': 'application/json',
        },
      )
          .timeout(ApiConfig.timeout);

      return _handle(response);
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your connection.',
      );
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  // Protected GET request
  static Future<Map<String, dynamic>> _get(
      String path, {
        required String token,
      }) async {
    try {
      final response = await http
          .get(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: authHeaders(token),
      )
          .timeout(ApiConfig.timeout);

      return _handle(response);
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your connection.',
      );
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  // Protected PATCH request
  static Future<Map<String, dynamic>> _patch(
      String path, {
        required String token,
      }) async {
    try {
      final response = await http
          .patch(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: authHeaders(token),
      )
          .timeout(ApiConfig.timeout);

      return _handle(response);
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your connection.',
      );
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  // Headers for protected API requests
  static Map<String, String> authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'secondServe__ $token',
  };

  // Shared POST request handler
  static Future<Map<String, dynamic>> _post(
      String path,
      Map<String, dynamic> body,
      ) async {
    try {
      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      )
          .timeout(ApiConfig.timeout);

      return _handle(response);
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your connection.',
      );
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  // Handle API response
  static Map<String, dynamic> _handle(http.Response response) {
    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Response body is not valid JSON.
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    final fieldErrors = <String, String>{};
    final errors = data['error'];

    if (errors is List) {
      for (final error in errors) {
        if (error is Map && error['field'] != null) {
          fieldErrors[error['field'].toString()] =
              (error['message'] ?? '').toString();
        }
      }
    }

    throw ApiException(
      (data['message'] ?? 'Something went wrong').toString(),
      statusCode: response.statusCode,
      fieldErrors: fieldErrors,
    );
  }
}
