
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/settings_switch_tile.dart';

void _showSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('common_coming_soon'.tr()),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _twoFactor = true;
  bool _biometric = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(title: 'security_title'.tr()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Text(
            'security_heading'.tr(),
            style: AppTextStyles.headline(context).copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'security_subtitle'.tr(),
            style: AppTextStyles.bodySmall(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),

          // Account Security
          _SectionCard(
            icon: AppIcons.security,
            title: 'security_account'.tr(),
            children: [
              _ChangePasswordRow(
                onTap: () => _showSoon(context),
              ),
              SettingsSwitchTile(
                icon: Icons.phonelink_lock_outlined,
                title: 'security_2fa'.tr(),
                subtitle: _twoFactor
                    ? 'security_2fa_on'.tr()
                    : 'security_2fa_off'.tr(),
                value: _twoFactor,
                onChanged: (value) {
                  setState(() {
                    _twoFactor = value;
                  });
                },
              ),
              SettingsSwitchTile(
                icon: Icons.fingerprint,
                title: 'security_biometric'.tr(),
                subtitle: 'security_biometric_sub'.tr(),
                value: _biometric,
                onChanged: (value) {
                  setState(() {
                    _biometric = value;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Login Activity
          _SectionCard(
            icon: Icons.history,
            title: 'security_login_activity'.tr(),
            children: [
              _DeviceRow(
                icon: Icons.smartphone,
                name: 'iPhone 13',
                details:
                'New York, USA • ${'security_active_now'.tr()}',
              ),
              _DeviceRow(
                icon: Icons.laptop_mac,
                name: 'MacBook Pro',
                details:
                'San Francisco, USA • ${'security_yesterday'.tr()}',
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Advanced
          _SectionCard(
            icon: Icons.warning_amber_rounded,
            title: 'security_advanced'.tr(),
            children: [
              Text(
                'security_dangerous'.tr(),
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => _showSoon(context),
                  icon: Icon(
                    Icons.person_off_outlined,
                    size: 18,
                    color: colors.error,
                  ),
                  label: Text(
                    'security_deactivate'.tr(),
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: colors.error,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: colors.textPrimary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.subtitle(context).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ChangePasswordRow extends StatelessWidget {
  final VoidCallback onTap;

  const _ChangePasswordRow({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.primaryTint,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.key_outlined,
                  size: 20,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'security_change_password'.tr(),
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'security_change_password_sub'.tr(),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                AppIcons.chevronRight,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  final IconData icon;
  final String name;
  final String details;

  const _DeviceRow({
    required this.icon,
    required this.name,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: colors.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  details,
                  style: AppTextStyles.caption(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}