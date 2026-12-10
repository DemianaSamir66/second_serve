import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';
import 'package:second_serve/core/widgets/success_dialog.dart';

class ForgetPasswordScreen extends StatefulWidget {

  final VoidCallback? onDone;

  const ForgetPasswordScreen({super.key, this.onDone});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ApiServices.forgetPassword(email: _emailController.text.trim());
      if (!mounted) return;
      await SuccessDialog.show(
        context,
        title: 'forget_sent_title'.tr(),
        message: 'forget_sent_message'.tr(),
        actionLabel: 'forget_sent_action'.tr(),
        icon: Icons.mark_email_read_outlined,
        onAction: widget.onDone,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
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
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24),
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
                        'forget_title'.tr(),
                        style: AppTextStyles.headlineLarge(context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'forget_subtitle'.tr(),
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 32),
                      CustomTextField(
                        label: 'forget_email'.tr(),
                        hintText: 'forget_email_hint'.tr(),
                        suffixIcon: AppIcons.email,
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailController,
                        validator: AppRegex.email,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
              child: CustomButton(
                text: 'forget_next'.tr(),
                isLoading: _loading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}