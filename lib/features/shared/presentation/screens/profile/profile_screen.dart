
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/auth_storage.dart';
import 'package:second_serve/core/widgets/profile_header.dart';
import 'package:second_serve/core/widgets/section_header.dart';
import 'package:second_serve/core/widgets/settings_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // GET /user/profile
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await ApiServices.getProfile();
      final user = data['user'];

      if (!mounted) return;

      setState(() {
        if (user is Map) {
          _user = Map<String, dynamic>.from(user);
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // Show language selection dialog
  Future<void> _showLanguageDialog() async {
    final colors = AppColors.of(context);
    final currentLocale = context.locale;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'profile_language'.tr(),
            style: AppTextStyles.headline(context),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguageOption(
                title: 'profile_language_english'.tr(),
                subtitle: 'English',
                selected: currentLocale.languageCode == 'en',
                onTap: () async {
                  Navigator.pop(dialogContext);
                  await context.setLocale(const Locale('en'));
                },
              ),
              Divider(color: colors.border),
              _LanguageOption(
                title: 'profile_language_arabic'.tr(),
                subtitle: 'العربية',
                selected: currentLocale.languageCode == 'ar',
                onTap: () async {
                  Navigator.pop(dialogContext);
                  await context.setLocale(const Locale('ar'));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    final navigator = Navigator.of(context);

    try {
      await ApiServices.logout();
    } on ApiException catch (_) {
      // حتى لو السيرفر رفض هنخرّج المستخدم من التطبيق
    }

    await AuthStorage.clear();

    navigator.pushNamedAndRemoveUntil(
      AppRouter.welcome,
          (route) => false,
    );
  }

  String _value(String key) {
    final value = _user?[key]?.toString() ?? '';
    return value.isEmpty ? '-' : value;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name = _user?['userName']?.toString() ?? '';

    return Scaffold(
      backgroundColor: colors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProfileHeader(
            title: 'profile_title'.tr(),
            name: _loading && name.isEmpty ? '...' : name,
            onBack: () => Navigator.of(context).maybePop(),
            onEditProfile: () {
              Navigator.of(context).pushNamed(AppRouter.editProfile);
            },
            editLabel: 'profile_edit_button'.tr(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  _ErrorBanner(
                    message: _error!,
                    onRetry: _load,
                  ),
                  const SizedBox(height: 16),
                ],

                SectionHeader(
                  title: 'profile_account_info'.tr(),
                  compact: true,
                ),
                const SizedBox(height: 8),

                _Group(
                  children: [
                    _InfoRow(
                      icon: AppIcons.email,
                      label: 'profile_email'.tr(),
                      value: _value('email'),
                    ),
                    _InfoRow(
                      icon: AppIcons.phone,
                      label: 'profile_phone'.tr(),
                      value: _value('phoneNumber'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SectionHeader(
                  title: 'profile_activity'.tr(),
                  compact: true,
                ),
                const SizedBox(height: 8),

                _Group(
                  children: [
                    SettingsTile(
                      icon: AppIcons.myOrders,
                      title: 'profile_donation_requests'.tr(),
                      onTap: null,
                    ),
                    SettingsTile(
                      icon: AppIcons.reservations,
                      title: 'profile_reservations'.tr(),
                      onTap: null,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SectionHeader(
                  title: 'profile_settings'.tr(),
                  compact: true,
                ),
                const SizedBox(height: 8),

                _Group(
                  children: [
                    SettingsTile(
                      icon: AppIcons.language,
                      title: 'profile_language'.tr(),
                      onTap: _showLanguageDialog,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SectionHeader(
                  title: 'profile_actions'.tr(),
                  compact: true,
                ),
                const SizedBox(height: 8),

                _Group(
                  children: [
                    _LogoutTile(
                      label: 'profile_logout'.tr(),
                      onTap: _logout,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      title: Text(
        title,
        style: AppTextStyles.body(context).copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption(context).copyWith(
          color: colors.textSecondary,
        ),
      ),
      trailing: selected
          ? Icon(
        Icons.check_circle,
        color: colors.primary,
      )
          : Icon(
        Icons.circle_outlined,
        color: colors.textMuted,
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;

  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: colors.border,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

// صف فيه أيقونة وعنوان صغير وتحته القيمة
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.settingsIcon,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.caption(context).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 15,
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

class _LogoutTile extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _LogoutTile({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  AppIcons.logout,
                  size: 16,
                  color: colors.error,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.body(context).copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.error,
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

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.error),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall(context).copyWith(
                color: colors.error,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text('profile_retry'.tr()),
          ),
        ],
      ),
    );
  }
}
