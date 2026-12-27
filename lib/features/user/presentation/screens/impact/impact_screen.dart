import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/widgets/achievement_badge_card.dart';

Color _deepGreen(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? AppColors.of(context).navSelected : AppColors.settingsIcon;
}

// ---------------------------------------------------------------------------
// الموديل: بيقرا رد GET /impact/me (و /impact/global)
// ---------------------------------------------------------------------------

double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

String _fmt(double v, {int digits = 0}) {
  final text = v.toStringAsFixed(digits);
  return digits > 0 && text.endsWith('.${'0' * digits}')
      ? v.toStringAsFixed(0)
      : text;
}

class _MonthPoint {
  final int month; // 1..12
  final double kg;
  const _MonthPoint(this.month, this.kg);
}

class _BadgeData {
  final String key;
  final bool unlocked;
  const _BadgeData(this.key, this.unlocked);
}

class _ImpactData {
  final double foodSavedKg;
  final int meals;
  final double co2Kg;
  final double carKm;
  final double trees;
  final double kWh;
  final double waterL;
  final List<_MonthPoint> monthly;
  final List<_BadgeData> badges;

  const _ImpactData({
    required this.foodSavedKg,
    required this.meals,
    required this.co2Kg,
    required this.carKm,
    required this.trees,
    required this.kWh,
    required this.waterL,
    required this.monthly,
    required this.badges,
  });

  factory _ImpactData.fromJson(Map<String, dynamic> j) {
    final equivalents = j['equivalents'] is Map
        ? Map<String, dynamic>.from(j['equivalents'] as Map)
        : <String, dynamic>{};

    final monthly = <_MonthPoint>[];
    if (j['monthly'] is List) {
      for (final m in j['monthly'] as List) {
        if (m is! Map) continue;
        // 'month' جاي بصيغة 2026-12
        final month = int.tryParse('${m['month']}'.split('-').last) ?? 0;
        monthly.add(_MonthPoint(month, _num(m['foodSavedKg'])));
      }
    }

    final badges = <_BadgeData>[];
    if (j['badges'] is List) {
      for (final b in j['badges'] as List) {
        if (b is! Map) continue;
        badges.add(_BadgeData('${b['key']}', b['unlocked'] == true));
      }
    }

    return _ImpactData(
      foodSavedKg: _num(j['foodSavedKg']),
      meals: _num(j['meals']).toInt(),
      co2Kg: _num(j['co2Kg']),
      carKm: _num(equivalents['carKm']),
      trees: _num(equivalents['trees']),
      kWh: _num(equivalents['kWh']),
      waterL: _num(equivalents['waterL']),
      monthly: monthly,
      badges: badges,
    );
  }
}

// الأيقونة واللون لكل شارة (حسب الـ key اللي الباك بيبعته)
IconData _badgeIcon(String key) => switch (key) {
  'ecoStarter' => AppIcons.eco,
  'streak5' => AppIcons.streak,
  'hero' => AppIcons.impact,
  _ => Icons.lock_outline,
};

// ---------------------------------------------------------------------------
// الشاشة
// ---------------------------------------------------------------------------

class ImpactScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onViewAllBadges;
  final VoidCallback? onShareTap;

  const ImpactScreen({
    super.key,
    this.onMenuTap,
    this.onProfileTap,
    this.onViewAllBadges,
    this.onShareTap,
  });

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  // 🔌 هدف الكربون اللي شريط التقدم بيتقاس عليه (كجم). الباك مبيبعتش progress،
  // غيّري الرقم ده لو الليدر حدد هدف تاني.
  static const double _carbonGoalKg = 500;

  _ImpactData? _me;
  double? _globalKg;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_me == null) setState(() => _loading = true);

    try {
      final results = await Future.wait([
        ApiServices.getMyImpact(),
        ApiServices.getGlobalImpact().then<Map<String, dynamic>?>((v) => v).catchError(
              (_) => null,
        ),
      ]);

      final mine = results[0];
      final global = results[1];

      final myImpact = mine?['impact'];
      if (myImpact is! Map) throw Exception('Invalid impact response.');

      double? globalKg;
      final globalImpact = global?['impact'];
      if (globalImpact is Map) {
        globalKg = _num(globalImpact['foodSavedKg']);
      }

      if (!mounted) return;
      setState(() {
        _me = _ImpactData.fromJson(Map<String, dynamic>.from(myImpact));
        _globalKg = globalKg;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'impact_error'.tr());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _monthLabel(int month) =>
      month >= 1 && month <= 12 ? 'impact_month_$month'.tr() : '';

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          _ImpactHeader(
            onMenuTap: widget.onMenuTap,
            onProfileTap: widget.onProfileTap,
          ),
          Expanded(child: _body(colors)),
        ],
      ),
    );
  }

  Widget _body(AppColors colors) {
    if (_loading && _me == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_me == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _error ?? 'impact_error'.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.body(context),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _load,
                child: Text('impact_retry'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    final me = _me!;
    final deep = _deepGreen(context);

    final labels = [for (final m in me.monthly) _monthLabel(m.month)];
    final values = [for (final m in me.monthly) m.kg];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          if (_globalKg != null) ...[
            _GlobalImpactCard(
              value: _fmt(_globalKg!, digits: 1),
              unit: 'impact_unit_kg'.tr(),
              message: 'impact_global_message'.tr(),
            ),
            const SizedBox(height: 28),
          ],

          _Heading(
            title: 'impact_dashboard_title'.tr(),
            subtitle: 'impact_dashboard_subtitle'.tr(),
          ),
          const SizedBox(height: 20),

          _FoodSavedCard(
            value: _fmt(me.foodSavedKg, digits: 1),
            unit: 'impact_unit_kg'.tr(),
            message: 'impact_food_message'.tr(args: ['${me.meals}']),
          ),
          const SizedBox(height: 16),

          _CarbonCard(
            total: _fmt(me.co2Kg, digits: 1),
            unit: 'impact_unit_kg'.tr(),
            progress: _carbonGoalKg <= 0 ? 0 : me.co2Kg / _carbonGoalKg,
            stats: [
              _MiniStat(
                icon: AppIcons.car,
                color: colors.accentDark,
                value: 'impact_stat_driving'.tr(args: [_fmt(me.carKm)]),
              ),
              _MiniStat(
                icon: AppIcons.trees,
                color: colors.primary,
                value: 'impact_stat_trees'.tr(args: [_fmt(me.trees, digits: 1)]),
              ),
              _MiniStat(
                icon: AppIcons.energy,
                color: colors.accent,
                value: 'impact_stat_energy'.tr(args: [_fmt(me.kWh)]),
              ),
              _MiniStat(
                icon: AppIcons.water,
                color: colors.textSecondary,
                value: 'impact_stat_water'.tr(args: [_fmt(me.waterL)]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _TreeCard(trees: _fmt(me.trees, digits: 1)),
          const SizedBox(height: 28),

          _Heading(title: 'impact_monthly_title'.tr(), size: 24),
          const SizedBox(height: 12),
          _MonthlyChartCard(
            labels: labels,
            values: values,
            // آخر شهر هو الشهر الحالي
            selectedIndex: labels.isEmpty ? -1 : labels.length - 1,
          ),
          const SizedBox(height: 28),

          _Heading(
            title: 'impact_journey_title'.tr(),
            size: 24,
            actionText: 'view_all'.tr(),
            onActionTap: widget.onViewAllBadges,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.navBorder),
            ),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 8,
              childAspectRatio: 0.8,
              children: [
                for (final b in me.badges)
                  AchievementBadgeCard(
                    title: 'impact_badge_${b.key}'.tr(),
                    icon: b.unlocked ? _badgeIcon(b.key) : Icons.lock_outline,
                    isUnlocked: b.unlocked,
                    color: switch (b.key) {
                      'streak5' => colors.accent,
                      'hero' => AppColors.settingsIcon,
                      _ => null,
                    },
                    showCard: false,
                    size: 64,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: widget.onShareTap ?? () {},
              icon: Icon(AppIcons.share, size: 18),
              label: Text(
                'impact_share'.tr(),
                style: AppTextStyles.button(context).copyWith(
                  color: colors.onPrimary,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: deep,
                foregroundColor: colors.onPrimary,
                elevation: 4,
                shadowColor: deep.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'impact_share_hint'.tr(),
              style: AppTextStyles.caption(context).copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _ImpactHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfileTap;

  const _ImpactHeader({this.onMenuTap, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.navBorder)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                onPressed: onMenuTap,
                icon: Icon(AppIcons.menu, color: colors.textPrimary),
              ),
              Expanded(
                child: Text(
                  'Second Serve',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline(context).copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onProfileTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8, start: 4),
                  child: ClipOval(
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.asset(
                        AppAssets.profile,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: colors.primaryTint,
                          child: Icon(
                            AppIcons.profile,
                            size: 20,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// عناصر مساعدة
// ---------------------------------------------------------------------------

class _Heading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onActionTap;
  final double size;

  const _Heading({
    required this.title,
    this.subtitle,
    this.actionText,
    this.onActionTap,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.headline(context).copyWith(
                  fontSize: size,
                  color: _deepGreen(context),
                ),
              ),
            ),
            if (actionText != null)
              GestureDetector(
                onTap: onActionTap,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionText!,
                      style: AppTextStyles.label(context).copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 16, color: colors.primary),
                  ],
                ),
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: AppTextStyles.body(context).copyWith(
              fontSize: 16,
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _EyebrowLabel extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _EyebrowLabel({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Text(
          text,
          style: AppTextStyles.caption(context).copyWith(
            color: colors.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// cards
// ---------------------------------------------------------------------------

class _GlobalImpactCard extends StatelessWidget {
  final String value;
  final String unit;
  final String message;

  const _GlobalImpactCard({
    required this.value,
    required this.unit,
    required this.message,
  });

  static const Color _lightGreen = Color(0xFF9DD090);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'impact_global_label'.tr(),
            style: AppTextStyles.caption(context).copyWith(
              color: _lightGreen.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTextStyles.headlineLarge(context).copyWith(
                  fontSize: 48,
                  color: _lightGreen,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: AppTextStyles.title(context).copyWith(
                  color: _lightGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.body(context).copyWith(
              color: _lightGreen.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodSavedCard extends StatelessWidget {
  final String value;
  final String unit;
  final String message;

  const _FoodSavedCard({
    required this.value,
    required this.unit,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final deep = _deepGreen(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [colors.surfaceAlt, colors.primaryTint],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.navBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EyebrowLabel(
            icon: AppIcons.food,
            iconColor: colors.accent,
            text: 'impact_total_food_saved'.tr(),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTextStyles.headlineLarge(context).copyWith(
                  fontSize: 48,
                  color: deep,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: AppTextStyles.title(context).copyWith(color: deep),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: AppTextStyles.body(context).copyWith(
              color: colors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.caption(context).copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CarbonCard extends StatelessWidget {
  final String total;
  final String unit;
  final double progress;
  final List<_MiniStat> stats;

  const _CarbonCard({
    required this.total,
    required this.unit,
    required this.progress,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.navBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _EyebrowLabel(
                  icon: AppIcons.co2,
                  iconColor: colors.primary,
                  text: 'impact_carbon_label'.tr(),
                ),
              ),
              Text(
                '$total $unit',
                style: AppTextStyles.subtitle(context).copyWith(
                  color: _deepGreen(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stats,
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: colors.border,
              valueColor: AlwaysStoppedAnimation(_deepGreen(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeCard extends StatelessWidget {
  final String trees;

  const _TreeCard({required this.trees});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.navBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EyebrowLabel(
            icon: AppIcons.trees,
            iconColor: colors.accentDark,
            text: 'impact_tree_label'.tr(),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                trees,
                style: AppTextStyles.headline(context).copyWith(
                  fontSize: 26,
                  color: colors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'impact_trees_planted'.tr(),
                style: AppTextStyles.body(context).copyWith(
                  fontSize: 16,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyChartCard extends StatelessWidget {
  final List<String> labels;
  final List<double> values;
  final int selectedIndex;

  const _MonthlyChartCard({
    required this.labels,
    required this.values,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final maxValue =
    values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    const maxBar = 90.0;

    return Container(
      width: double.infinity,
      height: 150,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.navBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (values[i] > 0 && maxValue > 0)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 14,
                      height: maxBar * (values[i] / maxValue),
                      decoration: BoxDecoration(
                        color: i == selectedIndex
                            ? colors.primary
                            : colors.primaryLight.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(context).copyWith(
                      color: i == selectedIndex
                          ? colors.textPrimary
                          : colors.textSecondary,
                      fontWeight: i == selectedIndex
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}