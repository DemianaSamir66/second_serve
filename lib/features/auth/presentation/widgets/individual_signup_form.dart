import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';

class IndividualSignupForm extends StatefulWidget {
  final VoidCallback? onRegister;

  const IndividualSignupForm({super.key, this.onRegister});

  @override
  State<IndividualSignupForm> createState() => _IndividualSignupFormState();
}

class _IndividualSignupFormState extends State<IndividualSignupForm> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _agreed = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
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
                      color: _agreed ? colors.primary : colors.checkboxBorder,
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
                      TextSpan(text: 'terms_conditions'.tr(), style: linkStyle),
                      TextSpan(text: 'terms_and'.tr()),
                      TextSpan(text: 'terms_privacy'.tr(), style: linkStyle),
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
          onPressed: widget.onRegister ?? () {},
        ),
      ],
    );
  }
}