import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/choice_chip_button.dart';
import 'package:second_serve/core/widgets/food_item_card.dart';
import 'package:second_serve/features/user/data/models/food_item.dart';
import 'package:second_serve/features/user/presentation/screens/home/ai_search_filter_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onCartTap;
  final VoidCallback? onProfileTap;

  const HomeScreen({
    super.key,
    this.onMenuTap,
    this.onCartTap,
    this.onProfileTap,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _filters = ['Open Now', 'Bread', 'Pastries', 'Desserts'];

  int _selectedFilter = 0;
  final Set<String> _saved = {};

  // داتا مؤقتة: بدّلها بالـ API. imageUrl من الـ backend (فاضي = placeholder)
  final List<FoodItem> _items = const [
    FoodItem(
        id: '1', name: 'Burger Bistro', imageUrl: '', distanceKm: 1.3, itemsLeft: 5),
    FoodItem(
        id: '2',
        name: 'Morning Mist Patisserie',
        imageUrl: '',
        distanceKm: 1.2,
        itemsLeft: 12),
    FoodItem(
        id: '3', name: 'The Hearthstone', imageUrl: '', distanceKm: 2.5, itemsLeft: 3),
    FoodItem(
        id: '4',
        name: 'Sweet Sunrise Bakehouse',
        imageUrl: '',
        distanceKm: 3.0,
        itemsLeft: 8),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          _HomeHeader(
            onMenuTap: widget.onMenuTap,
            onCartTap: widget.onCartTap,
            onProfileTap: widget.onProfileTap,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                Text(
                  'Rescue Food, Make a Difference.',
                  style: AppTextStyles.headlineLarge(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover affordable food near you and help reduce food waste.',
                  style: AppTextStyles.body(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                AiSearchBox(
                  initialQuery: 'cheap vegetarian meals, sourdough baguettes',
                  initialTags: [
                    AiSearchTag(
                      label: 'Vegetarian',
                      icon: AppIcons.eco,
                      color: colors.primary,
                    ),
                    AiSearchTag(
                      label: '< 2 km',
                      icon: AppIcons.location,
                      color: colors.blue,
                    ),
                    AiSearchTag(
                      label: '< \$8.00',
                      icon: Icons.attach_money,
                      color: colors.accentDark,
                    ),
                    const AiSearchTag(
                      label: 'Nut-Free',
                      icon: Icons.no_food_outlined,
                      color: Color(0xFF7B3FA0),
                    ),
                  ],
                  onSubmitted: (query) {
                    // TODO: ابعت الـ query للـ backend
                  },
                  onFiltersChanged: (minPrice, maxPrice, maxKm) {
                    // TODO: طبّق الفلاتر
                  },
                ),
                const SizedBox(height: 16),

                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ChoiceChipButton(
                      label: _filters[i],
                      icon: i == 0 ? AppIcons.time : null,
                      tone: ChipTone.primary,
                      isSelected: _selectedFilter == i,
                      onTap: () => setState(() => _selectedFilter = i),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                for (int i = 0; i < _items.length; i++) ...[
                  FoodItemCard(
                    title: _items[i].name,
                    image: _items[i].imageUrl,
                    distanceKm: _items[i].distanceKm,
                    itemsLeft: _items[i].itemsLeft,
                    featured: i == 0,
                    isSaved: _saved.contains(_items[i].id),
                    onToggleSave: () => setState(() {
                      final id = _items[i].id;
                      _saved.contains(id) ? _saved.remove(id) : _saved.add(id);
                    }),
                    onBuy: () {
                      // TODO:  food details / cart
                    },
                    onTap: () {
                      // TODO: Navigator.pushNamed(context, AppRouter.foodDetails)
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onCartTap;
  final VoidCallback? onProfileTap;

  const _HomeHeader({this.onMenuTap, this.onCartTap, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.navBorder)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                onPressed: onMenuTap,
                icon: Icon(AppIcons.menu, color: colors.textPrimary),
              ),
              Expanded(
                child: Text(
                  'Second serve',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline(context).copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
              IconButton(
                onPressed: onCartTap,
                icon: Icon(AppIcons.cart, color: colors.textPrimary),
              ),
              GestureDetector(
                onTap: onProfileTap,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8, left: 4),
                  child: ClipOval(
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.asset(
                        AppAssets.profile,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: colors.primaryTint,
                          child: Icon(AppIcons.profile,
                              size: 20, color: colors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}