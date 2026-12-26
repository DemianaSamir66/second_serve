import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/custom_button.dart';
import 'package:second_serve/core/widgets/custom_text_field.dart';
import 'package:second_serve/core/widgets/profile_header.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _name = '';

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// بيملا الحقول ببيانات المستخدم من GET /user/profile
  Future<void> _prefill() async {
    try {
      final data = await ApiServices.getProfile();
      final user = data['user'];
      if (user is! Map || !mounted) return;
      setState(() {
        _name = user['userName']?.toString() ?? '';
        _nameController.text = _name;
        _emailController.text = user['email']?.toString() ?? '';
        _phoneController.text = user['phoneNumber']?.toString() ?? '';
      });
    } on ApiException catch (_) {
      // الحقول تفضل فاضية لو التحميل فشل
    }
  }

  /// مفيش endpoint لتعديل البيانات في الباك لسه
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('common_coming_soon'.tr()),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProfileHeader(
            title: 'edit_profile_title'.tr(),
            name: _name,
            onBack: () => Navigator.of(context).maybePop(),
            onChangePhoto: () {},
            changePhotoHint: 'edit_change_photo'.tr(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        label: 'edit_full_name'.tr(),
                        hintText: 'edit_full_name_hint'.tr(),
                        prefixIcon: AppIcons.profile,
                        controller: _nameController,
                        validator: AppRegex.userName,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'edit_email'.tr(),
                        hintText: 'edit_email_hint'.tr(),
                        prefixIcon: AppIcons.email,
                        controller: _emailController,
                        enabled: false,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'edit_phone'.tr(),
                        hintText: 'edit_phone_hint'.tr(),
                        prefixIcon: AppIcons.phone,
                        keyboardType: TextInputType.phone,
                        controller: _phoneController,
                        validator: AppRegex.egyptianPhone,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'edit_save'.tr(),
                        onPressed: _save,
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
