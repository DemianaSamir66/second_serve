
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/auth_storage.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/section_header.dart';
import 'package:second_serve/core/widgets/settings_tile.dart';


import 'package:second_serve/features/shared/presentation/screens/profile/profile_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/profile/edit_profile_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/security_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/notification_settings_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/privacy_settings_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/help_support_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/report_problem_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/terms_policies_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const SettingsPreviewApp(),
    ),
  );
}


class SettingsPreviewApp extends StatelessWidget {
  const SettingsPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,

      initialRoute: AppRouter.settings,

      routes: {
        AppRouter.settings: (context) => const SettingsScreen(),
        AppRouter.profile: (context) => const ProfileScreen(),
        AppRouter.editProfile: (context) => const EditProfileScreen(),
        AppRouter.security: (context) => const SecurityScreen(),
        AppRouter.notificationSettings: (context) =>
        const NotificationSettingsScreen(),
        AppRouter.privacySettings: (context) =>
        const PrivacySettingsScreen(),
        AppRouter.helpSupport: (context) => const HelpSupportScreen(),
        AppRouter.reportProblem: (context) => const ReportProblemScreen(),
        AppRouter.termsPolicies: (context) => const TermsPoliciesScreen(),
      },
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }

  // Logout
  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);

    try {
      await ApiServices.logout();
    } on ApiException catch (_) {

    }

    await AuthStorage.clear();

    navigator.pushNamedAndRemoveUntil(
      AppRouter.welcome,
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(
        title: 'settings_title'.tr(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          SectionHeader(
            title: 'settings_account'.tr(),
            compact: true,
          ),
          const SizedBox(height: 8),

          _Group(
            children: [
              SettingsTile(
                icon: AppIcons.profile,
                title: 'settings_edit_profile'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.profile,
                ),
              ),
              SettingsTile(
                icon: AppIcons.security,
                title: 'settings_security'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.security,
                ),
              ),
              SettingsTile(
                icon: AppIcons.notification,
                title: 'settings_notifications'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.notificationSettings,
                ),
              ),
              SettingsTile(
                icon: AppIcons.privacy,
                title: 'settings_privacy'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.privacySettings,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          SectionHeader(
            title: 'settings_support_about'.tr(),
            compact: true,
          ),
          const SizedBox(height: 8),

          _Group(
            children: [
              SettingsTile(
                icon: AppIcons.help,
                title: 'settings_help'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.helpSupport,
                ),
              ),
              SettingsTile(
                icon: AppIcons.info,
                title: 'settings_terms'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.termsPolicies,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          SectionHeader(
            title: 'settings_actions'.tr(),
            compact: true,
          ),
          const SizedBox(height: 8),

          _Group(
            children: [
              SettingsTile(
                icon: AppIcons.report,
                title: 'settings_report'.tr(),
                onTap: () => _open(
                  context,
                  AppRouter.reportProblem,
                ),
              ),


              SettingsTile(
                icon: AppIcons.addAccount,
                title: 'settings_add_account'.tr(),
                onTap: null,
              ),

              _LogoutTile(
                label: 'settings_logout'.tr(),
                onTap: () => _logout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Group Widget
class _Group extends StatelessWidget {
  final List<Widget> children;

  const _Group({
    required this.children,
  });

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

// Logout Tile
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
