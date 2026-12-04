
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/utils/auth_storage.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onSignup;
  final VoidCallback? onForgotPassword;

  // Called after successful login with the account role.
  final ValueChanged<String>? onLoggedIn;

  const LoginScreen({
    super.key,
    this.onSignup,
    this.onForgotPassword,
    this.onLoggedIn,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _remember = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text)),
      );
  }

  Future<void> _submit() async {
    if (_loading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final data = await ApiServices.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      final user = data['user'];

      final role = user is Map
          ? (user['role'] ?? '').toString()
          : '';

      final userName = user is Map
          ? user['userName']?.toString()
          : null;

      final token = data['token']?.toString() ?? '';

      // Do not consider login successful without a token.
      if (token.isEmpty) {
        throw const ApiException(
          'Invalid server response. Authentication token is missing.',
        );
      }

      await AuthStorage.save(
        token: token,
        role: role,
        userName: userName,
      );

      if (!mounted) return;

      widget.onLoggedIn?.call(role);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'Something went wrong. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsetsDirectional.fromSTEB(
                  24, 16, 24, 24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment:
                        AlignmentDirectional.centerStart,
                        child: SquareBackButton(),
                      ),

                      const SizedBox(height: 48),

                      Text(
                        'login_title'.tr(),
                        textAlign: TextAlign.center,
                        style:
                        AppTextStyles.headlineLarge(context),
                      ),

                      const SizedBox(height: 40),

                      CustomTextField(
                        label: 'login_email'.tr(),
                        hintText: 'login_email_hint'.tr(),
                        suffixIcon: AppIcons.email,
                        keyboardType:
                        TextInputType.emailAddress,
                        controller: _emailController,
                        validator: AppRegex.email,
                        textInputAction: TextInputAction.next,
                      ),

                      const SizedBox(height: 16),

                      CustomTextField(
                        label: 'login_password'.tr(),
                        hintText: 'login_password_hint'.tr(),
                        isPassword: true,
                        controller: _passwordController,
                        validator: AppRegex.required,
                        textInputAction: TextInputAction.done,
                      ),

                      const SizedBox(height: 12),

                      // Remember Me + Forgot Password
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _remember = !_remember;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(
                                milliseconds: 150,
                              ),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: _remember
                                    ? colors.primary
                                    : colors.checkboxFill,
                                borderRadius:
                                BorderRadius.circular(4),
                                border: Border.all(
                                  color: _remember
                                      ? colors.primary
                                      : colors.checkboxBorder,
                                ),
                              ),
                              child: _remember
                                  ? Icon(
                                Icons.check,
                                size: 12,
                                color: colors.onPrimary,
                              )
                                  : null,
                            ),
                          ),

                          const SizedBox(width: 8),

                          Text(
                            'login_remember_me'.tr(),
                            style:
                            AppTextStyles.bodySmall(context)
                                .copyWith(
                              color: colors.textSecondary,
                            ),
                          ),

                          const Spacer(),

                          GestureDetector(
                            onTap: widget.onForgotPassword,
                            child: Text(
                              'login_forgot_password'.tr(),
                              style:
                              AppTextStyles.bodySmall(context)
                                  .copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      CustomButton(
                        text: 'login_button'.tr(),
                        isLoading: _loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Don't have an account? Sign Up
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'login_no_account'.tr(),
                    style:
                    AppTextStyles.bodySmall(context).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),

                  GestureDetector(
                    onTap: widget.onSignup,
                    child: Text(
                      'login_signup'.tr(),
                      style:
                      AppTextStyles.bodySmall(context).copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
