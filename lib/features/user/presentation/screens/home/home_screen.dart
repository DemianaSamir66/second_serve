import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/choice_chip_button.dart';
import 'package:second_serve/core/widgets/food_item_card.dart';
import 'package:second_serve/features/user/data/models/food_item.dart';
import 'package:second_serve/features/user/presentation/screens/home/ai_search_filter_screen.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/routes/app_router.dart';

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
  int _selectedFilter = 0;
  final Set<String> _saved = {};

  List<FoodItem> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  int _selectedIndex = 0;

  void _openDetails(int index) {
    setState(() => _selectedIndex = index);
    Navigator.of(context).pushNamed(
      AppRouter.foodDetails,
      arguments: _items[index],
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchListings();
  }

  // Get food listings from backend
  Future<void> _fetchListings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiServices.getListings();

      final listings = response['listings'];

      if (listings is! List) {
        throw Exception('Invalid listings response.');
      }

      final loadedItems = listings.map((item) {
        return FoodItem.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _items = loadedItems;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    // الأسماء المعروضة بس. لو بتبعتي الـ chip للباك كفلتر،
    // ابعتي قيمة ثابتة منفصلة مش النص المترجم.
    final filters = [
      'home_filter_open_now'.tr(),
      'home_filter_bread'.tr(),
      'home_filter_pastries'.tr(),
      'home_filter_desserts'.tr(),
    ];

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
                  'home_title'.tr(),
                  style: AppTextStyles.headlineLarge(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'home_subtitle'.tr(),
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
                    // TODO: Connect search to backend.
                  },
                  onFiltersChanged: (minPrice, maxPrice, maxKm) {
                    // TODO: Apply filters.
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ChoiceChipButton(
                      label: filters[i],
                      icon: i == 0 ? AppIcons.time : null,
                      tone: ChipTone.primary,
                      isSelected: _selectedFilter == i,
                      onTap: () {
                        setState(() => _selectedFilter = i);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Loading State
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )

                // Error State
                else if (_errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'home_error_message'.tr(),
                            style: AppTextStyles.body(context),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _fetchListings,
                            child: Text('home_try_again'.tr()),
                          ),
                        ],
                      ),
                    ),
                  )

                // Empty State
                else if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 48,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'home_empty_title'.tr(),
                            style: AppTextStyles.body(context),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'home_empty_message'.tr(),
                            style: AppTextStyles.body(context).copyWith(
                              color: colors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _fetchListings,
                            child: Text('home_refresh'.tr()),
                          ),
                        ],
                      ),
                    )

                  // Food Listings
                  else
                    for (int i = 0; i < _items.length; i++) ...[
                      FoodItemCard(
                        title: _items[i].name,
                        image: _items[i].imageUrl,
                        distanceKm: _items[i].distanceKm,
                        itemsLeft: _items[i].itemsLeft,
                        featured: i == 0,
                        selected: i == _selectedIndex,
                        isSaved: _saved.contains(_items[i].id),
                        onToggleSave: () {
                          setState(() {
                            final id = _items[i].id;

                            if (_saved.contains(id)) {
                              _saved.remove(id);
                            } else {
                              _saved.add(id);
                            }
                          });
                        },
                        onBuy: () => _openDetails(i),
                        onTap: () => _openDetails(i),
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

  const _HomeHeader({
    this.onMenuTap,
    this.onCartTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(color: colors.navBorder),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 6,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onMenuTap,
                icon: Icon(
                  AppIcons.menu,
                  color: colors.textPrimary,
                ),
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
                icon: Icon(
                  AppIcons.cart,
                  color: colors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: onProfileTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: 8,
                    start: 4,
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.asset(
                        AppAssets.profile,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: colors.primaryTint,
                          child: Icon(
                            AppIcons.profile,
                            size: 20,
                            color: colors.primary,
                          ),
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