
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _faqs = [
    ('faq1_q', 'faq1_a'),
    ('faq2_q', 'faq2_a'),
    ('faq3_q', 'faq3_a'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final query = _query.trim().toLowerCase();

    final visibleFaqs = _faqs.where((faq) {
      if (query.isEmpty) return true;

      return faq.$1.tr().toLowerCase().contains(query) ||
          faq.$2.tr().toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(
        title: 'help_title'.tr(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          CustomTextField(
            hintText: 'help_search_hint'.tr(),
            prefixIcon: Icons.search,
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            textInputAction: TextInputAction.search,
          ),

          const SizedBox(height: 28),

          Text(
            'help_top_questions'.tr(),
            style: AppTextStyles.title(context).copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          if (visibleFaqs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'help_no_results'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...visibleFaqs.map(
                  (faq) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        16,
                        0,
                        16,
                        16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      iconColor: colors.textSecondary,
                      collapsedIconColor: colors.textSecondary,
                      title: Text(
                        faq.$1.tr(),
                        style: AppTextStyles.body(context).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            faq.$2.tr(),
                            style: AppTextStyles.bodySmall(context).copyWith(
                              color: colors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
