
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';
import 'package:second_serve/core/widgets/success_dialog.dart';

class ForgetPasswordScreen extends StatefulWidget {
  final VoidCallback? onDone;

  const ForgetPasswordScreen({
    super.key,
    this.onDone,
  });

  @override
  State<ForgetPasswordScreen> createState() =>
      _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState
    extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  int _selected = 0; // 0 = Email, 1 = Phone
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> _submit() async {
    if (_loading) return;

    // Phone option is selectable, but the backend
    // currently supports email recovery only.
    if (_selected == 1) {
      _showMessage('forget_phone_unavailable'.tr());
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _loading = true);

    try {
      await ApiServices.forgetPassword(
        email: _emailController.text.trim(),
      );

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

      final message = e.fieldErrors.isNotEmpty
          ? e.fieldErrors.values.first
          : e.message;

      _showMessage(message);
    } catch (_) {
      if (!mounted) return;

      _showMessage('forget_general_error'.tr());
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
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            24, 16, 24, 32,
          ),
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

              _OptionCard(
                icon: AppIcons.email,
                title: 'forget_email'.tr(),
                subtitle: 'forget_email_sub'.tr(),
                selected: _selected == 0,
                onTap: () {
                  setState(() => _selected = 0);
                },
              ),

              const SizedBox(height: 12),

              _OptionCard(
                icon: AppIcons.phone,
                title: 'forget_phone'.tr(),
                subtitle: 'forget_phone_sub'.tr(),
                selected: _selected == 1,
                onTap: () {
                  setState(() => _selected = 1);
                },
              ),

              if (_selected == 0) ...[
                const SizedBox(height: 24),

                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: AppRegex.email,
                    decoration: InputDecoration(
                      labelText: 'forget_email'.tr(),
                      hintText: 'forget_email_hint'.tr(),
                      prefixIcon: Icon(
                        AppIcons.email,
                        color: colors.textMuted,
                      ),
                      filled: true,
                      fillColor: colors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colors.textMuted.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 24),
                Text(
                  'forget_phone_unavailable'.tr(),
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],

              const Spacer(),

              CustomButton(
                text: 'forget_next'.tr(),
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.inputFill,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyMedium(context)
                          .copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption(context).copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
