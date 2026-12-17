
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.token.trim().isEmpty) {
      _showMessage('Reset password token is missing.');
      return;
    }

    setState(() => _loading = true);

    try {
      await ApiServices.resetPassword(
        token: widget.token.trim(),
        newPassword: _passwordController.text,
        cPassword: _confirmPasswordController.text,
      );

      if (!mounted) return;

      _showMessage('Password changed successfully.');

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
            (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      _showMessage(
        e.fieldErrors.isNotEmpty
            ? e.fieldErrors.values.first
            : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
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
                padding: const EdgeInsetsDirectional.fromSTEB(
                  24, 16, 24, 24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SquareBackButton(),
                      ),

                      const SizedBox(height: 48),

                      Text(
                        'Reset Password',
                        style: AppTextStyles.headlineLarge(context),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Create a new password for your account.',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: colors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 32),

                      CustomTextField(
                        label: 'New Password',
                        hintText: 'Enter your new password',
                        controller: _passwordController,
                        isPassword: true,
                        validator: AppRegex.password,
                        textInputAction: TextInputAction.next,
                      ),

                      const SizedBox(height: 20),

                      CustomTextField(
                        label: 'Confirm Password',
                        hintText: 'Re-enter your new password',
                        controller: _confirmPasswordController,
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password.';
                          }

                          if (value != _passwordController.text) {
                            return 'Passwords do not match.';
                          }

                          return null;
                        },
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                24, 0, 24, 32,
              ),
              child: CustomButton(
                text: 'Reset Password',
                isLoading: _loading,
                onPressed: _resetPassword,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
