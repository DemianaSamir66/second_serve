
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';

class IndividualSignupForm extends StatefulWidget {
  final VoidCallback? onRegister;

  const IndividualSignupForm({super.key, this.onRegister});

  @override
  State<IndividualSignupForm> createState() =>
      _IndividualSignupFormState();
}

class _IndividualSignupFormState extends State<IndividualSignupForm> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _agreed = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _validateFields() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('validation_required'.tr());
      return false;
    }

    if (name.length < 3 || name.length > 55) {
      _showMessage('validation_name_length'.tr());
      return false;
    }

    final emailRegex = RegExp(
      r'^[\w.+-]+@[\w-]+\.[\w.-]+$',
    );

    if (!emailRegex.hasMatch(email)) {
      _showMessage('validation_email_invalid'.tr());
      return false;
    }

    if (password.length < 8 || password.length > 50) {
      _showMessage('validation_password_length'.tr());
      return false;
    }

    final passwordRegex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).+$',
    );

    if (!passwordRegex.hasMatch(password)) {
      _showMessage('validation_password_rules'.tr());
      return false;
    }

    if (password != confirmPassword) {
      _showMessage('validation_passwords_not_match'.tr());
      return false;
    }

    if (!_agreed) {
      _showMessage('signup_agree_required'.tr());
      return false;
    }

    return true;
  }

  Future<void> _handleRegister() async {
    if (_isLoading) return;

    if (!_validateFields()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await ApiServices.signUpCustomer(
        userName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        cPassword: _confirmController.text,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      await _showSuccessDialog();
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString());
    } finally {
      if (mounted && _isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showSuccessDialog() async {
    final colors = AppColors.of(context);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.background,
          title: Text(
            'signup_check_email_title'.tr(),
            style: AppTextStyles.headlineLarge(context).copyWith(
              color: colors.textPrimary,
            ),
          ),
          content: Text(
            'signup_check_email_message'.tr(),
            style: AppTextStyles.bodyMedium(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                widget.onRegister?.call();
              },
              child: Text(
                'signup_check_email_action'.tr(),
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          label: 'signup_full_name'.tr(),
          hintText: 'signup_full_name_hint'.tr(),
          suffixIcon: AppIcons.profile,
          controller: _nameController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'signup_email'.tr(),
          hintText: 'signup_email_hint'.tr(),
          suffixIcon: AppIcons.email,
          keyboardType: TextInputType.emailAddress,
          controller: _emailController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'signup_password'.tr(),
          hintText: 'signup_password_hint'.tr(),
          isPassword: true,
          controller: _passwordController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'signup_confirm_password'.tr(),
          hintText: 'signup_confirm_password_hint'.tr(),
          isPassword: true,
          controller: _confirmController,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _agreed = !_agreed;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _agreed
                        ? colors.primary
                        : colors.checkboxFill,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _agreed
                          ? colors.primary
                          : colors.checkboxBorder,
                    ),
                  ),
                  child: _agreed
                      ? Icon(
                    Icons.check,
                    size: 12,
                    color: colors.onPrimary,
                  )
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
                      ),
                      TextSpan(text: 'terms_and'.tr()),
                      TextSpan(
                        text: 'terms_privacy'.tr(),
                        style: linkStyle,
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
          text: _isLoading
              ? '...'
              : 'signup_register'.tr(),
          onPressed: _handleRegister,
        ),
      ],
    );
  }
}
