import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/auth_storage.dart';

enum DrawerDestination { orders, impact, settings, help, about }

class AppDrawer extends StatefulWidget {
  /// العنصر المظلّل (الشاشة الحالية)
  final DrawerDestination? selected;

  /// جوه UserMainScreen بيبدّل التاب. من أي شاشة تانية سيبيه null
  /// وهيفتح الشاشة الرئيسية على التاب المطلوب.
  final ValueChanged<int>? onSelectTab;

  const AppDrawer({super.key, this.selected, this.onSelectTab});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  late final Future<Map<String, dynamic>> _profileFuture = _loadProfile();

  Future<Map<String, dynamic>> _loadProfile() async {
    try {
      final response = await ApiServices.getProfile();
      final user = response['user'];
      if (user is Map) return Map<String, dynamic>.from(user);
    } catch (_) {}
    return {};
  }

  void _close() => Scaffold.maybeOf(context)?.closeDrawer();

  void _goToTab(int index) {
    _close();
    final onSelect = widget.onSelectTab;
    if (onSelect != null) {
      onSelect(index);
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.userMain,
          (route) => false,
      arguments: index,
    );
  }

  void _openPage(DrawerDestination destination, String route) {
    _close();
    if (widget.selected == destination) return;
    Navigator.of(context).pushNamed(route);
  }

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    _close();

    try {
      await ApiServices.logout();
    } catch (_) {
    }
    await AuthStorage.clear();

    navigator.pushNamedAndRemoveUntil(AppRouter.welcome, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Drawer(
      width: 285,
      backgroundColor: colors.background,
      child: SafeArea(
        child: Column(
          children: [
            FutureBuilder<Map<String, dynamic>>(
              future: _profileFuture,
              builder: (context, snapshot) {
                final user = snapshot.data ?? {};
                final name =
                    user['name'] ?? user['userName'] ?? user['username'];
                final email = user['email'];

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      bottom: BorderSide(color: colors.navBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Image.asset(
                            AppAssets.profile,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => CircleAvatar(
                              backgroundColor: colors.primaryTint,
                              child: Icon(Icons.person, color: colors.primary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.body(context).copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall(context).copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _DrawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'drawer_my_orders'.tr(),
                    selected: widget.selected == DrawerDestination.orders,
                    onTap: () => _goToTab(3),
                  ),
                  _DrawerItem(
                    icon: Icons.eco_outlined,
                    title: 'drawer_impact_tracker'.tr(),
                    selected: widget.selected == DrawerDestination.impact,
                    onTap: () => _goToTab(1),
                  ),
                  _DrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'drawer_settings'.tr(),
                    selected: widget.selected == DrawerDestination.settings,
                    onTap: () => _openPage(
                        DrawerDestination.settings, AppRouter.settings),
                  ),
                  _DrawerItem(
                    icon: Icons.help_outline,
                    title: 'drawer_help_center'.tr(),
                    selected: widget.selected == DrawerDestination.help,
                    onTap: () => _openPage(
                        DrawerDestination.help, AppRouter.helpSupport),
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    title: 'drawer_about_us'.tr(),
                    selected: widget.selected == DrawerDestination.about,
                    onTap: () =>
                        _openPage(DrawerDestination.about, AppRouter.aboutUs),
                  ),
                ],
              ),
            ),
            Divider(color: colors.navBorder, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: _DrawerItem(
                icon: Icons.logout,
                title: 'drawer_logout'.tr(),
                isLogout: true,
                onTap: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool selected;
  final bool isLogout;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final itemColor = isLogout ? colors.error : colors.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: selected ? colors.primaryTint : null,
        leading: Icon(
          icon,
          color: selected ? colors.primary : itemColor,
          size: 21,
        ),
        title: Text(
          title,
          style: AppTextStyles.body(context).copyWith(
            color: selected ? colors.primary : itemColor,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }
}