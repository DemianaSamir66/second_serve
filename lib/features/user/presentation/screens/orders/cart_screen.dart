import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/routes/app_router.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/shop_api.dart';

class CartScreen extends StatefulWidget {
  /// سهم الرجوع: في الناف بار بيرجّع لتاب الهوم.
  final VoidCallback? onBack;

  const CartScreen({super.key, this.onBack});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartData? _cart;
  bool _loading = true;
  String? _error;
  bool _showBreakdown = false;
  final Set<int> _busy = {}; // الأصناف اللي بتتعدّل دلوقتي

  @override
  void initState() {
    super.initState();
    _load();
    ShopApi.cartChanged.addListener(_load);
  }

  @override
  void dispose() {
    ShopApi.cartChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (_cart == null) setState(() => _loading = true);
    try {
      final cart = await ShopApi.getCart();
      if (!mounted) return;
      setState(() {
        _cart = cart;
        _error = null;
      });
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

  Future<void> _changeQuantity(CartProduct p, int quantity) async {
    if (_busy.contains(p.listingId)) return;
    setState(() => _busy.add(p.listingId));
    try {
      final cart = await ShopApi.addToCart(
        listingId: '${p.listingId}',
        quantity: quantity,
      );
      if (!mounted) return;
      setState(() => _cart = cart);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(p.listingId));
    }
  }

  Future<void> _remove(CartProduct p) async {
    if (_busy.contains(p.listingId)) return;
    setState(() => _busy.add(p.listingId));
    try {
      final cart = await ShopApi.removeFromCart(p.listingId);
      if (!mounted) return;
      setState(() => _cart = cart);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(p.listingId));
    }
  }

  String _money(double v) {
    final text = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '${'currency_egp'.tr()} $text';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final cart = _cart;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _header(colors),
            ),
            const SizedBox(height: 16),
            Expanded(child: _body(colors, cart)),
            if (cart != null && !cart.isEmpty) _checkoutPanel(colors, cart),
          ],
        ),
      ),
    );
  }

  Widget _body(AppColors colors, CartData? cart) {
    if (_loading && cart == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && cart == null) {
      return _message(
        colors,
        text: _error!,
        actionLabel: 'home_try_again'.tr(),
        onAction: _load,
      );
    }

    if (cart == null || cart.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            _message(colors, text: 'cart_empty'.tr()),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: cart.products.length,
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemBuilder: (_, i) => _cartItem(colors, cart.products[i]),
      ),
    );
  }

  Widget _message(
      AppColors colors, {
        required String text,
        String? actionLabel,
        VoidCallback? onAction,
      }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 40, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context).copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel)),
            ],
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
            onTap: widget.onBack ?? () => Navigator.maybePop(context),
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(Icons.chevron_left,
                  size: 27, color: colors.textPrimary),
            ),
          ),
        ),
        const SizedBox(width: 13),
        Text(
          'cart_title'.tr(),
          style: AppTextStyles.title(context).copyWith(fontSize: 16),
        ),
      ],
    );
  }

  Widget _cartItem(AppColors colors, CartProduct p) {
    final busy = _busy.contains(p.listingId);
    final imageUrl = p.imageUrl;

    final placeholder = Center(
      child: Icon(Icons.restaurant, color: colors.primary, size: 28),
    );

    return Opacity(
      opacity: busy ? 0.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 88,
              height: 88,
              color: colors.uploadFill,
              child: (imageUrl != null && imageUrl.startsWith('http'))
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
              )
                  : placeholder,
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
                          Text(
                            p.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium(context).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (p.restaurantName.isNotEmpty)
                            Text(
                              p.restaurantName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption(context).copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: busy ? null : () => _remove(p),
                      child: Container(
                        width: 21,
                        height: 21,
                        decoration: BoxDecoration(
                          color: colors.error,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _money(p.finalPrice),
                  style: AppTextStyles.subtitle(context),
                ),
                if (!p.available) ...[
                  const SizedBox(height: 4),
                  Text(
                    'cart_unavailable'.tr(),
                    style: AppTextStyles.caption(context).copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      _money(p.price),
                      style: AppTextStyles.caption(context).copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    _smallQuantityButton(
                      colors,
                      Icons.remove,
                      (!busy && p.quantity > 1)
                          ? () => _changeQuantity(p, p.quantity - 1)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '${p.quantity}',
                        style: AppTextStyles.caption(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _smallQuantityButton(
                      colors,
                      Icons.add,
                      (!busy && p.quantity < p.quantityLeft)
                          ? () => _changeQuantity(p, p.quantity + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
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
          child: Icon(icon, size: 13, color: colors.textPrimary),
        ),
      ),
    );
  }

  Widget _checkoutPanel(AppColors colors, CartData cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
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
                  'cart_delivery_address'.tr().toUpperCase(),
                  style: AppTextStyles.label(context).copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                // 🔌 العنوان مش في رد الباك بتاع السلة. لما يتفقوا عليه اربطي EDIT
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.inputFill,
                borderRadius: BorderRadius.circular(9),
              ),
              // 🔌 اكتبي العنوان هنا لما الباك يبعته
              child: const SizedBox.shrink(),
            ),
            const SizedBox(height: 22),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _showBreakdown = !_showBreakdown),
              child: Row(
                children: [
                  Text(
                    '${'cart_total'.tr().toUpperCase()}:',
                    style: AppTextStyles.bodySmall(context).copyWith(
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _money(cart.total),
                    style: AppTextStyles.title(context),
                  ),
                  const Spacer(),
                  Text(
                    'Breakdown',
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: colors.accent,
                      fontSize: 10,
                    ),
                  ),
                  Icon(
                    _showBreakdown
                        ? Icons.keyboard_arrow_down
                        : Icons.chevron_right,
                    size: 17,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
            if (_showBreakdown) ...[
              const SizedBox(height: 12),
              _breakdownRow(colors, 'cart_subtotal'.tr(), _money(cart.subTotal)),
              const SizedBox(height: 6),
              _breakdownRow(
                  colors, 'cart_delivery_fee'.tr(), _money(cart.deliveryFee)),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 51,
              child: ElevatedButton(
                // بيودّي على شاشة الدفع. إنشاء الأوردر نفسه بيتم من هناك
                onPressed: cart.allAvailable
                    ? () => Navigator.of(context)
                    .pushNamed(AppRouter.paymentMethods)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor:
                  colors.primary.withValues(alpha: 0.5),
                  disabledForegroundColor: colors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'cart_place_order'.tr().toUpperCase(),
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

  Widget _breakdownRow(AppColors colors, String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall(context).copyWith(
            color: colors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(value, style: AppTextStyles.bodySmall(context)),
      ],
    );
  }
}