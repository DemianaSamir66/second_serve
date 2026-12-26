import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/widgets/custom_app_bar.dart';
import 'package:second_serve/core/widgets/section_header.dart';
import 'package:second_serve/core/widgets/settings_switch_tile.dart';
import 'package:second_serve/core/theme/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {

  bool _push = true;
  bool _newDonations = true;
  bool _claimUpdates = true;
  bool _communityNews = false;
  bool _marketing = false;
  bool _weeklySummary = true;
  bool _importantUpdates = true;
  bool _urgentAlerts = false;

  Widget _gap() => const SizedBox(height: 8);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: CustomAppBar(title: 'notif_title'.tr()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          SectionHeader(title: 'notif_push_section'.tr(), compact: true),
          const SizedBox(height: 8),
          SettingsSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: 'notif_push_allow'.tr(),
            subtitle: 'notif_push_allow_sub'.tr(),
            value: _push,
            onChanged: (v) => setState(() => _push = v),
          ),
          _gap(),
          SettingsSwitchTile(
            icon: Icons.volunteer_activism_outlined,
            title: 'notif_new_donations'.tr(),
            value: _newDonations,
            onChanged: (v) => setState(() => _newDonations = v),
          ),
          _gap(),
          SettingsSwitchTile(
            icon: Icons.assignment_turned_in_outlined,
            title: 'notif_claim_updates'.tr(),
            value: _claimUpdates,
            onChanged: (v) => setState(() => _claimUpdates = v),
          ),
          _gap(),
          SettingsSwitchTile(
            icon: Icons.groups_outlined,
            title: 'notif_community_news'.tr(),
            value: _communityNews,
            onChanged: (v) => setState(() => _communityNews = v),
          ),
          _gap(),
          SettingsSwitchTile(
            icon: Icons.campaign_outlined,
            title: 'notif_marketing'.tr(),
            value: _marketing,
            onChanged: (v) => setState(() => _marketing = v),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'notif_email_section'.tr(), compact: true),
          const SizedBox(height: 8),
          SettingsSwitchTile(
            icon: Icons.mail_outline,
            title: 'notif_weekly_summary'.tr(),
            subtitle: 'notif_weekly_summary_sub'.tr(),
            value: _weeklySummary,
            onChanged: (v) => setState(() => _weeklySummary = v),
          ),
          _gap(),
          SettingsSwitchTile(
            icon: Icons.priority_high,
            title: 'notif_important_updates'.tr(),
            value: _importantUpdates,
            onChanged: (v) => setState(() => _importantUpdates = v),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'notif_sms_section'.tr(), compact: true),
          const SizedBox(height: 8),
          SettingsSwitchTile(
            icon: Icons.sms_outlined,
            title: 'notif_urgent_alerts'.tr(),
            subtitle: 'notif_urgent_alerts_sub'.tr(),
            value: _urgentAlerts,
            onChanged: (v) => setState(() => _urgentAlerts = v),
          ),
        ],
      ),
    );
  }
}
