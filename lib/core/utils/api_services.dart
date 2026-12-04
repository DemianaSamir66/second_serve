import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiConfig {
  ApiConfig._();

  /// إيميوليتر أندرويد: 10.0.2.2 هو اللاب
  static const String baseUrl = 'http://10.0.2.2:3000';
  static const Duration timeout = Duration(seconds: 15);
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// أخطاء الحقول (validation): اسم الحقل ورسالته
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

  /// تسجيل فرد (role = Customer)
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

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _post('/auth/login', {
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> resendConfirm({required String email}) {
    return _post('/auth/resendConfirm', {'email': email});
  }

  /// الهيدر المطلوب للطلبات اللي محتاجة تسجيل دخول
  static Map<String, String> authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'secondServe__ $token',
  };

  static Future<Map<String, dynamic>> _post(
      String path,
      Map<String, dynamic> body,
      ) async {
    try {
      final response = await http
          .post(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: {'Content-Type': 'application/json'},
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
    }
  }

  static Map<String, dynamic> _handle(http.Response response) {
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {}

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    final fieldErrors = <String, String>{};
    final errors = data['error'];
    if (errors is List) {
      for (final e in errors) {
        if (e is Map && e['field'] != null) {
          fieldErrors[e['field'].toString()] = (e['message'] ?? '').toString();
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