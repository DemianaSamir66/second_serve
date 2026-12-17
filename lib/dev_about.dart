import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/features/user/presentation/screens/about/about_us_screen.dart';
import 'package:second_serve/features/user/presentation/screens/about/contact_us_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const _DevApp(),
    ),
  );
}

class _DevApp extends StatelessWidget {
  const _DevApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      home: const ContactUsScreen(),
    );
  }
}