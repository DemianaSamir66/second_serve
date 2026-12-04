

import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/core/theme/text_styles.dart';

// TEMPORARY MAIN FOR PREVIEW ONLY
void main() {
  runApp(const CartPreviewApp());
}

class CartPreviewApp extends StatelessWidget {
  const CartPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: const CartScreen(),
    );
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<int> quantities = [2, 1];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(colors),
                    const SizedBox(height: 23),
                    ...List.generate(
                      quantities.length,
                          (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _cartItem(colors, index),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _checkoutPanel(colors),
          ],
        ),
      ),
    );
  }

  Widget _header(AppColors colors) {
    return Row(
      children: [
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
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
        ),
        const SizedBox(width: 13),
        Text(
          'Cart',
          style: AppTextStyles.title(context).copyWith(fontSize: 16),
        ),
      ],
    );
  }

  Widget _cartItem(AppColors colors, int index) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 88,
            height: 88,
            color: colors.uploadFill,
            child: Center(
              child: Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.uploadBorder),
                ),
                child: Icon(
                  Icons.add,
                  color: colors.primary,
                  size: 23,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _placeholder(colors, width: 100, height: 9),
                        const SizedBox(height: 6),
                        _placeholder(colors, width: 72, height: 9),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      if (quantities.length > 1) {
                        setState(() => quantities.removeAt(index));
                      }
                    },
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: BoxDecoration(
                        color: colors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _placeholder(colors, width: 48, height: 11),
              const SizedBox(height: 10),
              Row(
                children: [
                  _placeholder(colors, width: 22, height: 6),
                  const Spacer(),
                  _smallQuantityButton(
                    colors,
                    Icons.remove,
                    quantities[index] > 1
                        ? () => setState(() => quantities[index]--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${quantities[index]}',
                      style: AppTextStyles.caption(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _smallQuantityButton(
                    colors,
                    Icons.add,
                        () => setState(() => quantities[index]++),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _smallQuantityButton(
      AppColors colors,
      IconData icon,
      VoidCallback? onTap,
      ) {
    return Material(
      color: colors.border,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 21,
          height: 21,
          child: Icon(
            icon,
            size: 13,
            color: colors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _checkoutPanel(AppColors colors) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'DELIVERY ADDRESS',
                  style: AppTextStyles.label(context).copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'EDIT',
                  style: AppTextStyles.label(context).copyWith(
                    color: colors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 43,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: colors.inputFill,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _placeholder(
                  colors,
                  width: 175,
                  height: 8,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text(
                  'TOTAL:',
                  style: AppTextStyles.bodySmall(context).copyWith(
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 5),
                _placeholder(colors, width: 52, height: 15),
                const Spacer(),
                Text(
                  'Breakdown',
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: colors.accent,
                    fontSize: 10,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 17,
                  color: colors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 51,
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
                  'PLACE ORDER',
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
