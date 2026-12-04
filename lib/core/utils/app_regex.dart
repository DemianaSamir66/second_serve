import 'package:easy_localization/easy_localization.dart';

class AppRegex {
  AppRegex._();

  static final RegExp _email = RegExp(r'^[\w.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _egPhone = RegExp(r'^(\+20|0)?1[0125][0-9]{8}$');

  /// الاسم: من 3 لـ 55 حرف
  static String? userName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'validation_required'.tr();
    if (v.length < 3 || v.length > 55) return 'validation_name_length'.tr();
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'validation_required'.tr();
    if (!_email.hasMatch(v)) return 'validation_email_invalid'.tr();
    return null;
  }

  /// كلمة المرور: من 8 لـ 50 حرف، وفيها حرف كبير وحرف صغير ورقم
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'validation_required'.tr();
    if (v.length < 8 || v.length > 50) {
      return 'validation_password_length'.tr();
    }
    if (!_upper.hasMatch(v) || !_lower.hasMatch(v) || !_digit.hasMatch(v)) {
      return 'validation_password_rules'.tr();
    }
    return null;
  }

  /// تأكيد كلمة المرور: لازم يطابق كلمة المرور
  static String? confirmPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'validation_required'.tr();
    if (v != password) return 'validation_passwords_not_match'.tr();
    return null;
  }

  /// رقم الهاتف المصري (اختياري): لو فاضي يعدّي
  static String? egyptianPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (!_egPhone.hasMatch(v)) return 'validation_phone_invalid'.tr();
    return null;
  }

  /// حقل إجباري بس
  static String? required(String? value) {
    if ((value ?? '').trim().isEmpty) return 'validation_required'.tr();
    return null;
  }
}