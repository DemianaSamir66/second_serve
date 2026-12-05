
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/app_theme.dart';
import 'package:second_serve/core/theme/text_styles.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int selectedRating = 0;

  final TextEditingController commentController =
  TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen label
            Padding(
              padding: const EdgeInsets.only(
                left: 14,
                top: 15,
                bottom: 8,
              ),
              child: Text(
                'review_title'.tr(),
                style: AppTextStyles.caption(context).copyWith(
                  color: colors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),

            // Main review card
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 13,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Header
                            SizedBox(
                              height: 40,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 32,
                                    child: IconButton(
                                      padding: EdgeInsets.zero,
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: Icon(
                                        Icons.arrow_back_ios,
                                        color: colors.primary,
                                        size: 18,
                                      ),
                                    ),
                                  ),

                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'review_leave_title'.tr(),
                                        maxLines: 1,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.headline(
                                          context,
                                        ).copyWith(
                                          fontSize: 23,
                                          fontWeight: FontWeight.bold,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 32),
                                ],
                              ),
                            ),

                            // Reserved space for backend food image
                            // and food name. No dummy data.
                            const SizedBox(height: 190),

                            // Description
                            Text(
                              'review_description'.tr(),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body(context).copyWith(
                                fontSize: 19,
                                height: 1.25,
                                color: colors.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Rating stars
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (index) {
                                final rating = index + 1;

                                return Expanded(
                                  child: IconButton(
                                    tooltip: 'review_rating_semantics'.tr(
                                      namedArgs: {
                                        'rating': rating.toString(),
                                      },
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedRating = rating;
                                      });
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 35,
                                      minHeight: 38,
                                    ),
                                    icon: Icon(
                                      selectedRating >= rating
                                          ? Icons.star
                                          : Icons.star_border,
                                      size: 32,
                                      color: colors.primary,
                                    ),
                                  ),
                                );
                              }),
                            ),

                            const SizedBox(height: 20),

                            // Comment title
                            Text(
                              'review_comment_title'.tr(),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body(context).copyWith(
                                fontSize: 19,
                                color: colors.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Comment field
                            SizedBox(
                              height: 86,
                              child: TextField(
                                controller: commentController,
                                expands: true,
                                minLines: null,
                                maxLines: null,
                                textAlignVertical: TextAlignVertical.top,
                                style: AppTextStyles.body(context).copyWith(
                                  fontSize: 14,
                                  color: colors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'review_comment_hint'.tr(),
                                  hintMaxLines: 1,
                                  hintStyle: AppTextStyles.bodySmall(
                                    context,
                                  ).copyWith(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                  filled: true,
                                  fillColor: colors.inputFill,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(17),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(17),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(17),
                                    borderSide: BorderSide(
                                      color: colors.primary,
                                      width: 1.2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.all(13),
                                ),
                              ),
                            ),

                            const SizedBox(height: 34),

                            // Cancel and Submit buttons
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 43,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colors.primaryLight,
                                        foregroundColor: colors.primaryDark,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(25),
                                        ),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'review_cancel'.tr(),
                                          maxLines: 1,
                                          style: AppTextStyles.button(
                                            context,
                                          ).copyWith(
                                            fontSize: 14,
                                            color: colors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 15),

                                Expanded(
                                  child: SizedBox(
                                    height: 43,
                                    child: ElevatedButton(
                                      // Backend API will be connected later.
                                      onPressed: null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colors.primary,
                                        disabledBackgroundColor:
                                        colors.primary,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(25),
                                        ),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'review_submit'.tr(),
                                          maxLines: 1,
                                          style: AppTextStyles.button(
                                            context,
                                          ).copyWith(
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// Temporary main for independent screen preview.
// Keep this main when testing this screen separately.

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
      child: const ReviewPreviewApp(),
    ),
  );
}

class ReviewPreviewApp extends StatelessWidget {
  const ReviewPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const ReviewScreen(),
    );
  }
}
