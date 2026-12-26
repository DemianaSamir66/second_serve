
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:second_serve/core/utils/auth_storage.dart';

class ApiConfig {
  ApiConfig._();

  /// Production Backend URL
  static const String baseUrl =
      'https://tidy-lavender-scorpion-39.hostingersite.com';

  /// السيرفر ممكن يحتاج وقت لو كان نايم.
  static const Duration timeout = Duration(seconds: 30);
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// اسم الحقل ورسالة الخطأ الخاصة به.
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

  // =====================================================
  // AUTH - Requests without Token
  // =====================================================

  /// POST /auth
  /// Customer Sign Up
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
      'role': 'Customer',
    });
  }

  /// POST /auth/login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _post('/auth/login', {
      'email': email,
      'password': password,
    });
  }

  /// POST /auth/resendConfirm
  static Future<Map<String, dynamic>> resendConfirm({
    required String email,
  }) {
    return _post('/auth/resendConfirm', {
      'email': email,
    });
  }

  /// POST /auth/forget
  static Future<Map<String, dynamic>> forgetPassword({
    required String email,
  }) {
    return _post('/auth/forget', {
      'email': email,
    });
  }

  /// POST /auth/reset/:token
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

  // =====================================================
  // USER - Protected Requests
  // =====================================================

  /// GET /user/profile
  /// بيانات المستخدم الحالي.
  static Future<Map<String, dynamic>> getProfile() {
    return _authed('GET', '/user/profile');
  }

  /// POST /auth/logout
  static Future<Map<String, dynamic>> logout() {
    return _authed('POST', '/auth/logout');
  }

  /// GET /impact/me
  static Future<Map<String, dynamic>> getMyImpact() {
    return _authed('GET', '/impact/me');
  }

  /// GET /impact/global
  static Future<Map<String, dynamic>> getGlobalImpact() {
    return _getPublic('/impact/global');
  }

  // =====================================================
  // LISTINGS - Public API
  // =====================================================

  /// GET /listings
  /// عرض المنتجات في Home Screen.
  static Future<Map<String, dynamic>> getListings() {
    return _getPublic('/listings');
  }

  // =====================================================
  // NOTIFICATIONS - Protected API
  // =====================================================

  /// GET /notifications
  /// جلب الإشعارات.
  static Future<Map<String, dynamic>> getNotifications({
    required String token,
  }) {
    return _get('/notifications', token: token);
  }

  /// PATCH /notifications/:id/read
  /// تحديد الإشعار كمقروء.
  static Future<Map<String, dynamic>> markNotificationRead({
    required String token,
    required String id,
  }) {
    final encodedId = Uri.encodeComponent(id);

    return _patch(
      '/notifications/$encodedId/read',
      token: token,
    );
  }

  // =====================================================
  // AUTH HEADERS
  // =====================================================

  static Map<String, String> authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'secondServe__ $token',
  };

  // =====================================================
  // PUBLIC GET
  // =====================================================

  static Future<Map<String, dynamic>> _getPublic(
      String path,
      ) async {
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
      throw const ApiException(
        'Invalid server response.',
      );
    }
  }

  // =====================================================
  // PROTECTED GET
  // =====================================================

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
      throw const ApiException(
        'Invalid server response.',
      );
    }
  }

  // =====================================================
  // PROTECTED PATCH
  // =====================================================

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
      throw const ApiException(
        'Invalid server response.',
      );
    }
  }

  // =====================================================
  // PROTECTED REQUEST WITH SAVED TOKEN
  // =====================================================

  /// الطلبات التي تعتمد على Token محفوظ.
  ///
  /// لو السيرفر رجّع Token refreshed،
  /// بنحفظ الـ Token الجديد ونعيد الطلب مرة واحدة.
  static Future<Map<String, dynamic>> _authed(
      String method,
      String path, {
        bool retry = true,
      }) async {
    final token = await AuthStorage.getToken();

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Please login first',
        statusCode: 401,
      );
    }

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$path');
      final headers = authHeaders(token);

      final response = await (
          method == 'GET'
              ? http.get(uri, headers: headers)
              : http.post(uri, headers: headers)
      ).timeout(ApiConfig.timeout);

      final data = _decode(response);

      final newToken = data['token'];

      if (retry &&
          response.statusCode == 200 &&
          data['message'] == 'Token refreshed' &&
          newToken is String) {
        await AuthStorage.save(
          token: newToken,
          role: await AuthStorage.getRole() ?? '',
          userName: await AuthStorage.getUserName(),
        );

        return _authed(
          method,
          path,
          retry: false,
        );
      }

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
      throw const ApiException(
        'Invalid server response.',
      );
    }
  }

  // =====================================================
  // SHARED POST
  // =====================================================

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
      throw const ApiException(
        'Invalid server response.',
      );
    }
  }

  // =====================================================
  // DECODE RESPONSE
  // =====================================================

  static Map<String, dynamic> _decode(
      http.Response response,
      ) {
    try {
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Response body is not valid JSON.
    }

    return {};
  }

  // =====================================================
  // HANDLE RESPONSE
  // =====================================================

  static Map<String, dynamic> _handle(
      http.Response response,
      ) {
    final data = _decode(response);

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
