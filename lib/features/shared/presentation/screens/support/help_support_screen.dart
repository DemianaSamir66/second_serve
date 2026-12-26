import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/features/shared/presentation/widgets/faq_tile.dart';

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
    final q = _query.trim().toLowerCase();

    final visible = _faqs.where((f) {
      if (q.isEmpty) return true;
      return f.$1.tr().toLowerCase().contains(q) ||
          f.$2.tr().toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(title: 'help_title'.tr()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          CustomTextField(
            hintText: 'help_search_hint'.tr(),
            prefixIcon: AppIcons.search,
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: 24),
          Text(
            'help_top_questions'.tr(),
            style: AppTextStyles.title(context),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'help_no_results'.tr(),
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              FaqTile(
                question: visible[i].$1.tr(),
                answer: visible[i].$2.tr(),
              ),
            ],
        ],
      ),
    );
  }
}
