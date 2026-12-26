import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/features/user/presentation/widgets/app_drawer.dart';
import 'package:second_serve/core/widgets/custom_bottom_nav_bar.dart';
import 'package:second_serve/features/user/presentation/screens/home/home_screen.dart';
import 'package:second_serve/features/user/presentation/screens/impact/impact_screen.dart';
import 'package:second_serve/features/user/presentation/screens/notifications/notifications_screen.dart';
import 'package:second_serve/features/user/presentation/screens/orders/cart_screen.dart';

class UserMainScreen extends StatefulWidget {
  /// التاب اللي يفتح عليه: 0 الهوم، 1 الإمباكت، 2 الإشعارات، 3 الكارت
  final int initialIndex;

  const UserMainScreen({super.key, this.initialIndex = 0});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late int _index = widget.initialIndex.clamp(0, 3);

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _goHome() => setState(() => _index = 0);

  void _openProfile() => Navigator.of(context).pushNamed(AppRouter.profile);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(
        selected: switch (_index) {
          1 => DrawerDestination.impact,
          3 => DrawerDestination.orders,
          _ => null,
        },
        onSelectTab: (i) => setState(() => _index = i),
      ),
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onMenuTap: _openDrawer,
            onProfileTap: _openProfile,
            onCartTap: () => setState(() => _index = 3),
          ),
          ImpactScreen(
            onMenuTap: _openDrawer,
            onProfileTap: _openProfile,
          ),
          NotificationsScreen(onBack: _goHome),
          CartScreen(onBack: _goHome),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          NavItem(icon: AppIcons.home, label: 'nav_home'.tr()),
          NavItem(icon: AppIcons.impact, label: 'nav_impact'.tr()),
          NavItem(icon: AppIcons.notification, label: 'nav_notification'.tr()),
          NavItem(icon: AppIcons.cart, label: 'nav_cart'.tr()),
        ],
      ),
    );
  }
}