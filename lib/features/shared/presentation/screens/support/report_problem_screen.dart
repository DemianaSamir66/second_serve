
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/choice_chip_button.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/photo_upload_box.dart';

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  int _type = 0;

  static const _types = [
    'report_type_technical',
    'report_type_performance',
    'report_type_info',
    'report_type_other',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _showSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('common_coming_soon'.tr()),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _showSoon();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(
        title: 'report_title'.tr(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'report_intro'.tr(),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 22),

                    Text(
                      'report_what_help'.tr(),
                      style: AppTextStyles.label(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _types.length; i++)
                          ChoiceChipButton(
                            label: _types[i].tr(),
                            isSelected: _type == i,
                            tone: ChipTone.primary,
                            onTap: () {
                              setState(() {
                                _type = i;
                              });
                            },
                          ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    CustomTextField(
                      label: 'report_description'.tr(),
                      hintText: 'report_description_hint'.tr(),
                      controller: _descriptionController,
                      maxLines: 5,
                      validator: AppRegex.required,
                    ),

                    const SizedBox(height: 22),

                    Text(
                      'report_screenshot'.tr(),
                      style: AppTextStyles.label(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 10),

                    PhotoUploadBox(
                      label: 'report_upload_title'.tr(),
                      icon: Icons.camera_alt_outlined,
                      iconSize: 24,
                      backgroundColor: colors.primaryTint,
                      borderColor: colors.uploadBorder,
                      radius: 12,
                      aspectRatio: 3,
                      onTap: _showSoon,
                    ),

                    const SizedBox(height: 26),

                    CustomButton(
                      text: 'report_submit'.tr(),
                      trailingIcon: Icons.send_outlined,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
