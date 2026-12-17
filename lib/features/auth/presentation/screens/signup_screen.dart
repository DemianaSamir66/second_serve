
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/social_login_buttons.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';
import 'package:second_serve/features/auth/presentation/widgets/charity_signup_form.dart';
import 'package:second_serve/features/auth/presentation/widgets/individual_signup_form.dart';

class SignupScreen extends StatefulWidget {
  final VoidCallback? onLogin;

  const SignupScreen({
    super.key,
    this.onLogin,
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isCharity = _index == 1;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            24,
            16,
            24,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SquareBackButton(),
              ),
              const SizedBox(height: 16),

              Text(
                'signup_title'.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineLarge(context).copyWith(
                  color: isCharity
                      ? colors.primary
                      : colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),

              Text(
                isCharity
                    ? 'signup_subtitle_charity'.tr()
                    : 'signup_subtitle_individual'.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  _Tab(
                    label: 'signup_tab_individual'.tr(),
                    icon: Icons.person_outline,
                    selected: !isCharity,
                    onTap: () {
                      setState(() => _index = 0);
                    },
                  ),
                  const SizedBox(width: 8),
                  _Tab(
                    label: 'signup_tab_charity'.tr(),
                    icon: Icons.account_balance_outlined,
                    selected: isCharity,
                    onTap: () {
                      setState(() => _index = 1);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: KeyedSubtree(
                  key: ValueKey(_index),
                  child: isCharity
                      ? const CharitySignupForm()
                      : IndividualSignupForm(
                    onRegistered: widget.onLogin,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: colors.border,
                      height: 1,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'signup_or_continue_with'.tr(),
                      style: AppTextStyles.caption(context).copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: colors.border,
                      height: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              SocialIconsRow(
                onGoogle: () {},
                onFacebook: () {},
                onApple: () {},
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'signup_have_account'.tr(),
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onLogin,
                    child: Text(
                      'signup_login'.tr(),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final foregroundColor =
    selected ? colors.onPrimary : colors.textPrimary;

    return Expanded(
      child: Material(
        color: selected ? colors.primary : colors.inputFill,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: foregroundColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
