import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/success_dialog.dart';

class IndividualSignupForm extends StatefulWidget {
  /// بيودّي على Login: بيتنفذ من نافذة "افتح إيميلك"، ومن رابط Login
  /// اللي بيظهر في الشريط لو الإيميل متسجّل قبل كده
  final VoidCallback? onRegistered;

  const IndividualSignupForm({super.key, this.onRegistered});

  @override
  State<IndividualSignupForm> createState() => _IndividualSignupFormState();
}

class _IndividualSignupFormState extends State<IndividualSignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _agreed = false;
  bool _loading = false;

  // لينكات الشروط والخصوصية
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()..onTap = _openTerms;
    _privacyTap = TapGestureRecognizer()..onTap = _openPrivacy;
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _openTerms() {
    Navigator.of(context).pushNamed(AppRouter.termsPolicies);
  }

  void _openPrivacy() {
    Navigator.of(context).pushNamed(AppRouter.termsPolicies);
  }

  /// شريط صغير بيطلع من تحت. لو [offerLogin] صح، بيظهر فيه رابط "Login"
  void _showMessage(String text, {bool offerLogin = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: offerLogin ? 6 : 4),
          action: offerLogin
              ? SnackBarAction(
            label: 'signup_go_login'.tr(),
            onPressed: () => widget.onRegistered?.call(),
          )
              : null,
        ),
      );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      _showMessage('signup_agree_required'.tr());
      return;
    }

    setState(() => _loading = true);
    try {
      await ApiServices.signUpCustomer(
        userName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        cPassword: _confirmController.text,
      );

      if (!mounted) return;

      await SuccessDialog.show(
        context,
        title: 'signup_check_email_title'.tr(),
        message: 'signup_check_email_message'.tr(),
        actionLabel: 'signup_check_email_action'.tr(),
        icon: Icons.mark_email_read_outlined,
        onAction: widget.onRegistered,
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      final message =
      e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message;

      final allErrors = [
        e.message,
        ...e.fieldErrors.values,
      ].join(' ').toLowerCase();

      final alreadyExists = allErrors.contains('already exist') ||
          allErrors.contains('email already') ||
          allErrors.contains('email is already') ||
          allErrors.contains('email exists') ||
          allErrors.contains('email is ready exit');

      if (alreadyExists) {
        _showMessage('signup_email_exists'.tr(), offerLogin: true);
      } else {
        _showMessage(message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final baseStyle = AppTextStyles.bodySmall(context).copyWith(
      color: colors.textSecondary,
    );
    final linkStyle = baseStyle.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'signup_full_name'.tr(),
            hintText: 'signup_full_name_hint'.tr(),
            suffixIcon: AppIcons.profile,
            controller: _nameController,
            validator: AppRegex.userName,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'signup_email'.tr(),
            hintText: 'signup_email_hint'.tr(),
            suffixIcon: AppIcons.email,
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
            validator: AppRegex.email,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'signup_password'.tr(),
            hintText: 'signup_password_hint'.tr(),
            isPassword: true,
            controller: _passwordController,
            validator: AppRegex.password,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'signup_confirm_password'.tr(),
            hintText: 'signup_confirm_password_hint'.tr(),
            isPassword: true,
            controller: _confirmController,
            validator: (v) =>
                AppRegex.confirmPassword(v, _passwordController.text),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),

          // الموافقة على الشروط
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _agreed ? colors.primary : colors.checkboxFill,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color:
                        _agreed ? colors.primary : colors.checkboxBorder,
                      ),
                    ),
                    child: _agreed
                        ? Icon(Icons.check, size: 12, color: colors.onPrimary)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: baseStyle,
                      children: [
                        TextSpan(text: 'terms_agree'.tr()),
                        TextSpan(
                          text: 'terms_conditions'.tr(),
                          style: linkStyle,
                          recognizer: _termsTap,
                        ),
                        TextSpan(text: 'terms_and'.tr()),
                        TextSpan(
                          text: 'terms_privacy'.tr(),
                          style: linkStyle,
                          recognizer: _privacyTap,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          CustomButton(
            text: 'signup_register'.tr(),
            isLoading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}