
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/features/user/presentation/screens/payment/add_card_screen.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() =>
      _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String selectedPayment = 'mastercard';

  static const double totalAmount = 96;

  final List<Map<String, String>> paymentMethods = [
    {'id': 'cash', 'title': 'payment_cash'},
    {'id': 'visa', 'title': 'payment_visa'},
    {'id': 'mastercard', 'title': 'payment_mastercard'},
    {'id': 'paypal', 'title': 'payment_paypal'},
  ];

  void _openAddCard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddCardScreen(),
      ),
    );
  }

  void _confirmPayment() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = AppColors.of(dialogContext);

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'payment_demo_title'.tr(),
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'payment_demo_message'.tr(),
            style: TextStyle(
              color: colors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'payment_ok'.tr(),
                style: TextStyle(color: colors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(colors),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 28),
                    _buildPaymentMethods(colors),
                    const SizedBox(height: 28),
                    _buildEmptyCard(colors),
                    const SizedBox(height: 18),
                    _buildAddNewButton(colors),
                    const SizedBox(height: 35),
                    _buildTotal(colors),
                    const SizedBox(height: 25),
                    _buildPayButton(colors),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppColors colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Text(
            'payment_title'.tr(),
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods(AppColors colors) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paymentMethods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final method = paymentMethods[index];
          final id = method['id']!;
          final isSelected = selectedPayment == id;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedPayment = id;
              });
            },
            child: SizedBox(
              width: 82,
              child: Column(
                children: [
                  Container(
                    height: 76,
                    width: 76,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? colors.accent
                            : colors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildPaymentLogo(id),
                        if (isSelected)
                          Positioned(
                            top: 2,
                            right: 2,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: colors.accent,
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    method['title']!.tr(),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentLogo(String id) {
    switch (id) {
      case 'cash':
        return const Icon(
          Icons.savings_outlined,
          size: 32,
          color: Color(0xFFE89B45),
        );

      case 'visa':
        return const Text(
          'VISA',
          style: TextStyle(
            color: Color(0xFF174A8B),
            fontSize: 19,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        );

      case 'mastercard':
        return SizedBox(
          width: 43,
          height: 30,
          child: Stack(
            children: [
              Positioned(
                left: 2,
                child: Container(
                  width: 27,
                  height: 27,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEB001B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: 2,
                child: Container(
                  width: 27,
                  height: 27,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF79E1B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );

      case 'paypal':
        return const Text(
          'PayPal',
          style: TextStyle(
            color: Color(0xFF003087),
            fontSize: 17,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        );

      default:
        return const Icon(Icons.credit_card);
    }
  }

  Widget _buildEmptyCard(AppColors colors) {
    final selectedMethod = paymentMethods.firstWhere(
          (method) => method['id'] == selectedPayment,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: colors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.credit_card_outlined,
              size: 32,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            'payment_no_card_selected'.tr(
              namedArgs: {
                'method': selectedMethod['title']!.tr(),
              },
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'payment_no_card_description'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddNewButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _openAddCard,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.accent,
          side: BorderSide(
            color: colors.accent,
            width: 1.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'payment_add_new'.tr(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildTotal(AppColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'payment_total'.tr(),
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          'L.E ${totalAmount.toStringAsFixed(0)}',
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildPayButton(AppColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _confirmPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'payment_pay_confirm'.tr(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// Preview only.
// احذفي main والـ Preview عند تشغيل التطبيق الأساسي.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const PaymentPreviewApp(),
    ),
  );
}

class PaymentPreviewApp extends StatelessWidget {
  const PaymentPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const PaymentMethodsScreen(),
    );
  }
}
