import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/shop_api.dart';
import 'package:second_serve/features/user/data/models/food_item.dart';
import 'package:flutter_svg/flutter_svg.dart';
class FoodDetailsScreen extends StatefulWidget {
  const FoodDetailsScreen({super.key});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int quantity = 1;

  FoodItem? _item;
  ListingDetails? _details;
  bool _loading = true;
  String? _error;
  bool _adding = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    // الأكلة اللي اتبعتت من الهوم
    _item = ModalRoute.of(context)?.settings.arguments as FoodItem?;
    _load();
  }

  Future<void> _load() async {
    final item = _item;
    if (item == null) {
      setState(() {
        _loading = false;
        _error = 'Something went wrong. Please try again.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final details = await ShopApi.getListing(item.id);
      if (!mounted) return;
      setState(() => _details = details);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addToCart() async {
    final item = _item;
    if (item == null || _adding) return;

    setState(() => _adding = true);
    try {
      await ShopApi.addToCart(listingId: item.id, quantity: quantity);
      ShopApi.cartChanged.value++; // الـ Cart تعمل refresh
      if (!mounted) return;
      _snack('cart_added'.tr());
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    } catch (_) {
      if (!mounted) return;
      _snack('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  // ---------- تنسيق التاريخ والوقت ----------

  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _time(DateTime d) {
    final isAr = context.locale.languageCode == 'ar';
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final period = d.hour < 12 ? (isAr ? 'ص' : 'AM') : (isAr ? 'م' : 'PM');
    return '$h:$m $period';
  }

  String? _pickupText(ListingDetails? d) {
    if (d?.pickupFrom == null || d?.pickupTo == null) return null;
    return '${_time(d!.pickupFrom!)} - ${_time(d.pickupTo!)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final item = _item;
    final d = _details;

    final maxQuantity = (d?.quantityLeft ?? item?.itemsLeft ?? 1) < 1
        ? 1
        : (d?.quantityLeft ?? item?.itemsLeft ?? 1);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _foodImage(colors, item?.imageUrl),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _foodHeader(
                          colors,
                          name: d?.title ?? item?.name,
                          location: d?.restaurantLine,
                          expiry: d?.expiresAt == null
                              ? null
                              : _date(d!.expiresAt!),
                        ),
                        const SizedBox(height: 18),
                        _pickupTime(colors, _pickupText(d)),
                        const SizedBox(height: 20),
                        _description(colors, d?.description),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          _errorRow(colors),
                        ],
                        if (d != null && d.ingredients.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Text(
                            'food_details_ingredients'.tr().toUpperCase(),
                            style: AppTextStyles.label(context).copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _ingredientsGrid(colors, d.ingredients),

                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _bottomPanel(colors, price: d?.price, maxQuantity: maxQuantity),
        ],
      ),
    );
  }

  Widget _errorRow(AppColors colors) {
    return Row(
      children: [
        Icon(Icons.error_outline, size: 18, color: colors.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _error!,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: colors.error,
            ),
          ),
        ),
        TextButton(
          onPressed: _loading ? null : _load,
          child: Text('home_try_again'.tr()),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // الصورة
  // ---------------------------------------------------------------------------

  Widget _foodImage(AppColors colors, String? imageUrl) {
    final placeholder = Center(child: _addImageButton(colors, size: 62));

    final Widget image = (imageUrl != null && imageUrl.startsWith('http'))
        ? Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: 285,
      errorBuilder: (_, __, ___) => placeholder,
    )
        : placeholder;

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
            child: image,
          ),
        ),
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 14,
          start: 18,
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
      child: Icon(Icons.add, size: size * 0.52, color: colors.primary),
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
          child: Icon(Icons.chevron_left, size: 27, color: colors.textPrimary),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // الاسم والمطعم وتاريخ الانتهاء
  // ---------------------------------------------------------------------------

  Widget _foodHeader(
      AppColors colors, {
        required String? name,
        required String? location,
        required String? expiry,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name != null
                  ? Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headline(context),
              )
                  : _placeholder(colors, width: 145, height: 18),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_on, color: colors.error, size: 16),
                  const SizedBox(width: 5),
                  Flexible(
                    child: (location != null && location.isNotEmpty)
                        ? Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: colors.textMuted,
                      ),
                    )
                        : _placeholder(colors, width: 92, height: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minWidth: 112),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: colors.accent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'food_details_expiry_date'.tr().toUpperCase(),
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              expiry != null
                  ? Text(
                expiry,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              )
                  : Container(
                width: 53,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pickupTime(AppColors colors, String? pickup) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, color: colors.accent, size: 18),
          const SizedBox(width: 7),
          Text(
            'food_details_pickup_time'.tr(),
            style: AppTextStyles.bodySmall(context),
          ),
          const SizedBox(width: 7),
          pickup != null
              ? Text(
            pickup,
            style: AppTextStyles.bodySmall(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          )
              : _placeholder(colors, width: 62, height: 9),
        ],
      ),
    );
  }

  Widget _description(AppColors colors, String? text) {
    if (text != null && text.trim().isNotEmpty) {
      return Text(
        text,
        style: AppTextStyles.body(context).copyWith(
          color: colors.textMuted,
          height: 1.6,
        ),
      );
    }
    // لسه بيحمّل، أو الأكلة من غير وصف
    if (!_loading) return const SizedBox.shrink();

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

  // ---------------------------------------------------------------------------
  // المكونات (اللي فيها مسببات حساسية بتظهر بعلامة تحذير)
  // ---------------------------------------------------------------------------

  static const Map<String, String> _ingredientIcons = {
    'broccoli': 'assets/icons/ingredients/Broccoli.svg',
    'chicken': 'assets/icons/ingredients/chicken.svg',
    'garlic': 'assets/icons/ingredients/Garlic.svg',
    'ginger': 'assets/icons/ingredients/Ginger.svg',
    'onion': 'assets/icons/ingredients/onion.svg',
    'orange': 'assets/icons/ingredients/Orange.svg',
    'salt': 'assets/icons/ingredients/salt.svg',
    'walnut': 'assets/icons/ingredients/Walnut.svg',
    'pepper': 'assets/icons/ingredients/Pappers(Alergy).svg',
    'peppers': 'assets/icons/ingredients/Pappers(Alergy).svg',
  };

  String? _iconFor(String name) {
    final lower = name.toLowerCase();
    for (final entry in _ingredientIcons.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null; // مفيش أيقونة: بنرجع للورقة
  }
  Widget _ingredientsGrid(AppColors colors, List<Ingredient> ingredients) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: ingredients.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 10,
        crossAxisSpacing: 7,
        mainAxisExtent: 76,
      ),
      itemBuilder: (context, index) {
        final ingredient = ingredients[index];
        final accent = ingredient.isAllergen ? colors.error : colors.primary;
        final svg = _iconFor(ingredient.name);

        Widget icon;
        if (ingredient.isAllergen) {
          // الحساسية دايماً بعلامة التحذير
          icon = Icon(Icons.warning_amber_rounded, size: 21, color: accent);
        } else if (svg != null) {
          icon = SvgPicture.asset(
            svg,
            width: 24,
            height: 24,
            placeholderBuilder: (_) =>
                Icon(Icons.eco_outlined, size: 21, color: accent),
          );
        } else {
          icon = Icon(Icons.eco_outlined, size: 21, color: accent);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(child: icon),
            ),
            const SizedBox(height: 7),
            Text(
              ingredient.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context),
            ),
          ],
        );
      },
    );
  }
  // ---------------------------------------------------------------------------
  // الشريط اللي تحت
  // ---------------------------------------------------------------------------

  Widget _bottomPanel(
      AppColors colors, {
        required double? price,
        required int maxQuantity,
      }) {
    final canAdd = _item != null && !_adding;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 17),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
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
                price != null
                    ? Text(
                  '${'currency_egp'.tr()} ${(price * quantity).toStringAsFixed(price == price.roundToDouble() ? 0 : 2)}',
                  style: AppTextStyles.title(context),
                )
                    : _placeholder(colors, width: 76, height: 19),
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
                  quantity < maxQuantity
                      ? () => setState(() => quantity++)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: canAdd ? _addToCart : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor:
                  colors.primary.withValues(alpha: 0.6),
                  disabledForegroundColor: colors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _adding
                    ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.onPrimary,
                  ),
                )
                    : Text(
                  'food_details_add_to_cart'.tr().toUpperCase(),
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