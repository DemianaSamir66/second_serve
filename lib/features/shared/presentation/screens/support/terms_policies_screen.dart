import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';

class TermsPoliciesScreen extends StatelessWidget {
  const TermsPoliciesScreen({super.key});

  /// مفاتيح عناوين الصفوف (نصوصها القانونية لسه ما اتكتبتش)
  static const _items = [
    'terms_service',
    'terms_privacy_policy',
    'terms_cookie',
    'terms_guidelines',
    'terms_licenses',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(title: 'terms_title'.tr()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Text(
            'terms_heading'.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineLarge(context).copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'terms_subtitle'.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, color: colors.border),
                  _PolicyRow(title: _items[i].tr()),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'terms_updated'.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'terms_version'.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(context).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  final String title;

  const _PolicyRow({required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      child: InkWell(
        // الصفحات القانونية لسه ما اتكتبتش
        onTap: null,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.body(context).copyWith(fontSize: 15),
                  ),
                ),
                Icon(AppIcons.chevronRight, size: 20, color: colors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
