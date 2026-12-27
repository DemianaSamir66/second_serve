import 'package:flutter/material.dart';

// Auth Screens
import 'package:second_serve/features/auth/presentation/screens/forget_password_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/login_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/signup_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/splash_screen.dart';
import 'package:second_serve/features/auth/presentation/screens/welcome_screen.dart';

// User Screens
import 'package:second_serve/features/user/presentation/screens/user_main_screen.dart';
import 'package:second_serve/features/user/presentation/screens/about/about_us_screen.dart';
import 'package:second_serve/features/user/presentation/screens/about/contact_us_screen.dart';
import 'package:second_serve/features/user/presentation/screens/home/food_details_screen.dart';
import 'package:second_serve/features/user/presentation/screens/impact/impact_screen.dart';
import 'package:second_serve/features/user/presentation/screens/notifications/notifications_screen.dart';
import 'package:second_serve/features/user/presentation/screens/orders/cart_screen.dart';
import 'package:second_serve/features/user/presentation/screens/orders/review_screen.dart';
import 'package:second_serve/features/user/presentation/screens/payment/add_card_screen.dart';
import 'package:second_serve/features/user/presentation/screens/payment/payment_methods_screen.dart';

// Shared Screens
import 'package:second_serve/features/shared/presentation/screens/profile/edit_profile_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/profile/profile_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/notification_settings_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/privacy_settings_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/security_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/settings/settings_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/help_support_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/report_problem_screen.dart';
import 'package:second_serve/features/shared/presentation/screens/support/terms_policies_screen.dart';

class AppRouter {
  AppRouter._();

  // Auth Routes
  static const splash = '/';
  static const welcome = '/welcome';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgetPassword = '/forget-password';
  static const resetPassword = '/reset-password';

  // User Routes
  static const userMain = '/user';
  static const aiSearchFilter = '/user/ai-search-filter';
  static const foodDetails = '/user/food-details';
  static const impact = '/user/impact';
  static const cart = '/user/cart';
  static const review = '/user/review';
  static const paymentMethods = '/user/payment-methods';
  static const addCard = '/user/add-card';
  static const notifications = '/user/notifications';
  static const aboutUs = '/user/about-us';
  static const contactUs = '/user/contact-us';

  // Shared Routes
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const notificationSettings = '/settings/notifications';
  static const security = '/settings/security';
  static const privacySettings = '/settings/privacy';
  static const helpSupport = '/help-support';
  static const reportProblem = '/report-problem';
  static const termsPolicies = '/terms-policies';

  // Charity Routes
  static const charityMain = '/charity';
  static const donateFood = '/charity/donate-food';
  static const activeDonations = '/charity/active-donations';
  static const donationDetails = '/charity/donation-details';
  static const removeListing = '/charity/remove-listing';
  static const charityImpact = '/charity/impact';
  static const charityNotifications = '/charity/notifications';

  static final Map<String, WidgetBuilder> routes = {
    // ---------- Auth ----------

    splash: (context) => SplashScreen(
      onFinished: () {
        Navigator.of(context).pushReplacementNamed(onboarding);
      },
    ),

    onboarding: (context) => const OnboardingScreen(),

    welcome: (context) => WelcomeScreen(
      onEmail: () {
        Navigator.of(context).pushNamed(signup);
      },
    ),

    signup: (context) => SignupScreen(
      onLogin: () {
        Navigator.of(context).pushReplacementNamed(login);
      },
    ),

    login: (context) => LoginScreen(
      onSignup: () {
        Navigator.of(context).pushReplacementNamed(signup);
      },
      onForgotPassword: () {
        Navigator.of(context).pushNamed(forgetPassword);
      },
      onLoggedIn: (role) {
        // مؤقتًا كل الأدوار تنتقل إلى شاشة المستخدم الرئيسية.
        Navigator.of(context).pushNamedAndRemoveUntil(
          userMain,
              (route) => false,
        );
      },
    ),

    forgetPassword: (context) => ForgetPasswordScreen(
      onDone: () {
        Navigator.of(context).pushNamed(resetPassword);
      },
    ),

    resetPassword: (context) {
      final token =
          ModalRoute.of(context)?.settings.arguments as String? ?? '';

      return ResetPasswordScreen(token: token);
    },

    // ---------- User ----------

    userMain: (context) => UserMainScreen(
      initialIndex: ModalRoute.of(context)?.settings.arguments as int? ?? 0,
    ),
    foodDetails: (context) => const FoodDetailsScreen(),

    cart: (context) => CartScreen(
      onBack: () => Navigator.of(context).pop(),
    ),

    review: (context) => const ReviewScreen(),

    paymentMethods: (context) => const PaymentMethodsScreen(),

    addCard: (context) => const AddCardScreen(),

    notifications: (context) => NotificationsScreen(
      onBack: () => Navigator.of(context).pop(),
    ),

    impact: (context) => const ImpactScreen(),

    aboutUs: (context) => const AboutUsScreen(),

    contactUs: (context) => const ContactUsScreen(),

    // ---------- Shared: Profile ----------

    profile: (context) => const ProfileScreen(),

    editProfile: (context) => const EditProfileScreen(),

    // ---------- Shared: Settings ----------

    settings: (context) => const SettingsScreen(),

    notificationSettings: (context) =>
    const NotificationSettingsScreen(),

    security: (context) => const SecurityScreen(),

    privacySettings: (context) => const PrivacySettingsScreen(),

    // ---------- Shared: Support ----------

    helpSupport: (context) => const HelpSupportScreen(),

    reportProblem: (context) => const ReportProblemScreen(),

    termsPolicies: (context) => const TermsPoliciesScreen(),

  };
}