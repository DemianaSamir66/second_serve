import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/photo_upload_box.dart';
import 'package:second_serve/core/widgets/social_login_buttons.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Second Serve - Charity Signup',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const CharitySignupScreen(),
    );
  }
}

// شاشة مؤقتة لتجربة الفورم وباقي الجزء اللي تحت Register
class CharitySignupScreen extends StatelessWidget {
  const CharitySignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CharitySignupForm(onRegister: () {}),
              const SizedBox(height: 24),

              // Or continue with
              Row(
                children: [
                  Expanded(child: Divider(color: colors.border, height: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'signup_or_continue_with'.tr(),
                      style: AppTextStyles.caption(context).copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: colors.border, height: 1)),
                ],
              ),
              const SizedBox(height: 20),

              SocialIconsRow(
                onGoogle: () {},
                onFacebook: () {},
                onApple: () {},
              ),
              const SizedBox(height: 20),

              // Already have an account? Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'signup_have_account'.tr(),
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      'signup_login'.tr(),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// CharitySignupForm
// ==========================================

class CharitySignupForm extends StatefulWidget {
  final VoidCallback? onRegister;

  const CharitySignupForm({super.key, this.onRegister});

  @override
  State<CharitySignupForm> createState() => _CharitySignupFormState();
}

class _CharitySignupFormState extends State<CharitySignupForm> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _licenseController = TextEditingController();
  final _facebookController = TextEditingController();
  final _personController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _charityType;
  bool _agreed = false;

  static const _charityTypes = [
    'charity_type_food_bank',
    'charity_type_shelter',
    'charity_type_orphanage',
    'charity_type_kitchen',
    'charity_type_other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _licenseController.dispose();
    _facebookController.dispose();
    _personController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.label(context).copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final baseStyle = AppTextStyles.bodySmall(context).copyWith(
      color: colors.textSecondary,
    );
    final linkStyle = baseStyle.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          label: 'charity_name'.tr(),
          hintText: 'charity_name_hint'.tr(),
          suffixIcon: Icons.business_outlined,
          controller: _nameController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'charity_email'.tr(),
          hintText: 'charity_email_hint'.tr(),
          suffixIcon: AppIcons.email,
          keyboardType: TextInputType.emailAddress,
          controller: _emailController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // رقم الترخيص + سطر التحقق
        CustomTextField(
          label: 'charity_license'.tr(),
          hintText: 'charity_license_hint'.tr(),
          suffixIcon: Icons.badge_outlined,
          controller: _licenseController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(AppIcons.done, size: 14, color: colors.primary),
            const SizedBox(width: 6),
            Text(
              'charity_verification_required'.tr(),
              style: AppTextStyles.caption(context).copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'charity_facebook'.tr(),
          hintText: 'charity_facebook_hint'.tr(),
          suffixIcon: Icons.badge_outlined,
          keyboardType: TextInputType.url,
          controller: _facebookController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // رفع شهادة التسجيل
        _label(context, 'charity_certificate'.tr()),
        PhotoUploadBox(
          label: 'charity_upload_title'.tr(),
          hint: 'charity_upload_hint'.tr(),
          icon: Icons.cloud_upload_outlined,
          iconSize: 24,
          iconColor: colors.primary,
          badgeIcon: AppIcons.addPhoto,
          backgroundColor: colors.uploadFill,
          borderColor: colors.uploadBorder,
          radius: 8,
          aspectRatio: 327 / 100,
          onTap: () {},
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'charity_person'.tr(),
          hintText: 'charity_person_hint'.tr(),
          suffixIcon: AppIcons.profile,
          controller: _personController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // رقم الهاتف: خانة كود الدولة + الحقل
        _label(context, 'charity_phone'.tr()),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.inputFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🇪🇬', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text('+20', style: AppTextStyles.bodyMedium(context)),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomTextField(
                  hintText: 'charity_phone_hint'.tr(),
                  suffixIcon: AppIcons.phone,
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'charity_address'.tr(),
          hintText: 'charity_address_hint'.tr(),
          suffixIcon: AppIcons.location,
          controller: _addressController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // نوع الجمعية
        _label(context, 'charity_type'.tr()),
        DropdownButtonFormField<String>(
          initialValue: _charityType,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: colors.textSecondary,
          ),
          dropdownColor: colors.surface,
          style: AppTextStyles.body(context),
          decoration: InputDecoration(
            hintText: 'charity_type_hint'.tr(),
            hintStyle: AppTextStyles.body(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
          items: [
            for (final key in _charityTypes)
              DropdownMenuItem(value: key, child: Text(key.tr())),
          ],
          onChanged: (v) => setState(() => _charityType = v),
        ),
        const SizedBox(height: 16),

        CustomTextField(
          label: 'signup_password'.tr(),
          hintText: 'signup_password_hint'.tr(),
          isPassword: true,
          controller: _passwordController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'signup_confirm_password'.tr(),
          hintText: 'signup_confirm_password_hint'.tr(),
          isPassword: true,
          controller: _confirmController,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 16),

        // الموافقة على الشروط
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _agreed = !_agreed),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _agreed ? colors.primary : colors.checkboxFill,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _agreed ? colors.primary : colors.checkboxBorder,
                    ),
                  ),
                  child: _agreed
                      ? Icon(Icons.check, size: 12, color: colors.onPrimary)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: baseStyle,
                    children: [
                      TextSpan(text: 'terms_agree'.tr()),
                      TextSpan(text: 'terms_conditions'.tr(), style: linkStyle),
                      TextSpan(text: 'terms_and'.tr()),
                      TextSpan(text: 'terms_privacy'.tr(), style: linkStyle),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        CustomButton(
          text: 'signup_register'.tr(),
          onPressed: widget.onRegister ?? () {},
        ),
      ],
    );
  }
}