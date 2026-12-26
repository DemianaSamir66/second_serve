
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/auth_storage.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/widgets/custom_bottom_nav_bar.dart';

import 'package:second_serve/features/user/presentation/screens/home/home_screen.dart';
import 'package:second_serve/features/user/presentation/screens/impact/impact_screen.dart';
import 'package:second_serve/features/user/presentation/screens/notifications/notifications_screen.dart';
import 'package:second_serve/features/user/presentation/screens/orders/cart_screen.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({super.key});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  int _index = 0;

  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<Map<String, dynamic>> _loadProfile() async {
    final response = await ApiServices.getProfile();
    final user = response['user'];

    if (user is Map) {
      return Map<String, dynamic>.from(user);
    }

    return {};
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _goToTab(int index) {
    Navigator.pop(context);
    setState(() => _index = index);
  }

  void _openPage(String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  Future<void> _logout() async {
    Navigator.pop(context);

    try {
      await ApiServices.logout();
    } catch (_) {
      // Clear local session even if the logout request fails.
    }

    await AuthStorage.clear();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRouter.welcome,
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onMenuTap: _openDrawer,
            onCartTap: () => setState(() => _index = 3),
          ),
          const ImpactScreen(),
          NotificationsScreen(
            onBack: () => setState(() => _index = 0),
          ),
          const CartScreen(),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),

        items: const [
          NavItem(icon: Icons.home_outlined, label: 'Home'),
          NavItem(icon: Icons.eco_outlined, label: 'Impact'),
          NavItem(
            icon: Icons.notifications_none,
            label: 'Notification',
          ),
          NavItem(icon: Icons.shopping_cart_outlined, label: 'My Cart'),

        items: [
          NavItem(icon: AppIcons.home, label: 'nav_home'.tr()),
          NavItem(icon: AppIcons.impact, label: 'nav_impact'.tr()),
          NavItem(icon: AppIcons.notification, label: 'nav_notification'.tr()),
          NavItem(icon: AppIcons.cart, label: 'nav_cart'.tr()),
        ],

      ),
    );
  }

  Widget _buildDrawer() {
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

                final name = user['name'] ??
                    user['userName'] ??
                    user['username'];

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
                            errorBuilder: (_, __, ___) {
                              return CircleAvatar(
                                backgroundColor: colors.primaryTint,
                                child: Icon(
                                  Icons.person,
                                  color: colors.primary,
                                ),
                              );
                            },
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
                                color: colors.textPrimary,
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
                    onTap: () => _goToTab(3),
                  ),
                  _DrawerItem(
                    icon: Icons.eco_outlined,
                    title: 'drawer_impact_tracker'.tr(),
                    selected: _index == 1,
                    onTap: () => _goToTab(1),
                  ),
                  _DrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'drawer_settings'.tr(),
                    onTap: () => _openPage(AppRouter.settings),
                  ),
                  _DrawerItem(
                    icon: Icons.help_outline,
                    title: 'drawer_help_center'.tr(),
                    onTap: () => _openPage(AppRouter.helpSupport),
                  ),
                  _DrawerItem(
                    icon: Icons.info_outline,
                    title: 'drawer_about_us'.tr(),
                    onTap: () => _openPage(AppRouter.aboutUs),
                  ),
                ],
              ),
            ),

            Divider(color: colors.navBorder, height: 1),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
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

    final itemColor = isLogout
        ? colors.error
        : colors.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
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
