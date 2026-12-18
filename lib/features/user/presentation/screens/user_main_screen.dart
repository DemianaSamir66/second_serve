import 'package:flutter/material.dart';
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
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onCartTap: () => setState(() => _index = 3)),
          const ImpactScreen(),
          NotificationsScreen(onBack: () => setState(() => _index = 0)),
          const CartScreen(),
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