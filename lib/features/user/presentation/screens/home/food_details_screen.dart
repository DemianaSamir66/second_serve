
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/core/theme/text_styles.dart';

// TEMPORARY MAIN FOR PREVIEW ONLY
void main() {
  runApp(const FoodDetailsPreviewApp());
}

class FoodDetailsPreviewApp extends StatelessWidget {
  const FoodDetailsPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: const FoodDetailsScreen(),
    );
  }
}

class FoodDetailsScreen extends StatefulWidget {
  const FoodDetailsScreen({super.key});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int quantity = 1;

  final List<IconData> ingredientIcons = const [
    Icons.grain,
    Icons.egg_alt_outlined,
    Icons.spa_outlined,
    Icons.eco_outlined,
    Icons.grass,
    Icons.energy_savings_leaf,
    Icons.park_outlined,
    Icons.circle_outlined,
    Icons.nature_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _foodImage(colors),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _foodHeader(colors),
                        const SizedBox(height: 18),
                        _pickupTime(colors),
                        const SizedBox(height: 20),
                        _description(colors),
                        const SizedBox(height: 22),
                        Text(
                          'INGREDIENTS',
                          style: AppTextStyles.label(context).copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ingredientsGrid(colors),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _bottomPanel(colors),
        ],
      ),
    );
  }

  Widget _foodImage(AppColors colors) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(28),
          ),
          child: Container(
            height: 285,
            width: double.infinity,
            color: colors.uploadFill,
            child: Center(
              child: _addImageButton(colors, size: 62),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 14,
          left: 18,
          child: _backButton(colors),
        ),
      ],
    );
  }

  Widget _addImageButton(AppColors colors, {double size = 42}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: colors.uploadBorder),
      ),
      child: Icon(
        Icons.add,
        size: size * 0.52,
        color: colors.primary,
      ),
    );
  }

  Widget _backButton(AppColors colors) {
    return Material(
      color: colors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            Icons.chevron_left,
            size: 27,
            color: colors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _foodHeader(AppColors colors) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _placeholder(colors, width: 145, height: 18),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_on, color: colors.error, size: 16),
                  const SizedBox(width: 5),
                  _placeholder(colors, width: 92, height: 10),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 112,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          decoration: BoxDecoration(
            color: colors.accent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'EXPIRATION DATE',
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 53,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pickupTime(AppColors colors) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, color: colors.accent, size: 18),
          const SizedBox(width: 7),
          Text('Pickup:', style: AppTextStyles.bodySmall(context)),
          const SizedBox(width: 7),
          _placeholder(colors, width: 62, height: 9),
        ],
      ),
    );
  }

  Widget _description(AppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _placeholder(colors, width: double.infinity, height: 9),
        const SizedBox(height: 9),
        _placeholder(colors, width: double.infinity, height: 9),
        const SizedBox(height: 9),
        _placeholder(colors, width: 205, height: 9),
      ],
    );
  }

  Widget _ingredientsGrid(AppColors colors) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: ingredientIcons.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 10,
        crossAxisSpacing: 7,
        mainAxisExtent: 76,
      ),
      itemBuilder: (context, index) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: colors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ingredientIcons[index],
                size: 21,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 7),
            _placeholder(colors, width: 34, height: 6),
          ],
        );
      },
    );
  }

  Widget _bottomPanel(AppColors colors) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 17),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                _placeholder(colors, width: 76, height: 19),
                const Spacer(),
                _quantityButton(
                  colors,
                  Icons.remove,
                  quantity > 1 ? () => setState(() => quantity--) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '$quantity',
                    style: AppTextStyles.bodyMedium(context),
                  ),
                ),
                _quantityButton(
                  colors,
                  Icons.add,
                      () => setState(() => quantity++),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  disabledBackgroundColor: colors.primary,
                  disabledForegroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'ADD TO CART',
                  style: AppTextStyles.button(context).copyWith(
                    color: colors.onPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quantityButton(
      AppColors colors,
      IconData icon,
      VoidCallback? onTap,
      ) {
    return Material(
      color: colors.border,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: colors.textPrimary),
        ),
      ),
    );
  }

  Widget _placeholder(
      AppColors colors, {
        required double width,
        required double height,
      }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.inputFill,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
