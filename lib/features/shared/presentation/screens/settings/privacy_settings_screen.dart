import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/section_header.dart';
import 'package:second_serve/core/widgets/settings_switch_tile.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() =>
      _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _orgVisibility = true;
  bool _locationSharing = false;
  bool _showImpact = true;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final footerStyle = AppTextStyles.caption(context).copyWith(
      color: colors.textSecondary,
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(
        title: 'privacy_title'.tr(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          SectionHeader(
            title: 'privacy_section'.tr(),
            compact: true,
          ),

          const SizedBox(height: 8),

          SettingsSwitchTile(
            icon: Icons.public,
            title: 'privacy_org_visibility'.tr(),
            subtitle: 'privacy_org_visibility_sub'.tr(),
            value: _orgVisibility,
            onChanged: (value) {
              setState(() {
                _orgVisibility = value;
              });
            },
          ),

          const SizedBox(height: 8),

          SettingsSwitchTile(
            icon: Icons.location_on_outlined,
            title: 'privacy_location'.tr(),
            subtitle: 'privacy_location_sub'.tr(),
            value: _locationSharing,
            onChanged: (value) {
              setState(() {
                _locationSharing = value;
              });
            },
          ),

          const SizedBox(height: 8),

          SettingsSwitchTile(
            icon: Icons.bar_chart,
            title: 'privacy_impact'.tr(),
            subtitle: 'privacy_impact_sub'.tr(),
            value: _showImpact,
            onChanged: (value) {
              setState(() {
                _showImpact = value;
              });
            },
          ),

          const SizedBox(height: 24),

          Text.rich(
            TextSpan(
              style: footerStyle,
              children: [
                TextSpan(
                  text: 'privacy_footer_start'.tr(),
                ),
                TextSpan(
                  text: 'privacy_footer_link'.tr(),
                  style: footerStyle.copyWith(
                    color: colors.textPrimary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}