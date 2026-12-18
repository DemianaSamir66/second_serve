import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/widgets/achievement_badge_card.dart';

Color _deepGreen(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? AppColors.of(context).navSelected : AppColors.settingsIcon;
}

class _Badge {
  final String title;
  final IconData icon;
  final bool unlocked;
  final Color? color;

  const _Badge(this.title, this.icon, this.unlocked, [this.color]);
}

class ImpactScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final deep = _deepGreen(context);

    // داتا مؤقتة: بدّلها بالـ API
    final badges = <_Badge>[
      _Badge('Eco Starter', AppIcons.eco, true),
      _Badge('5 Streak', AppIcons.streak, true, colors.accent),
      _Badge('Hero', AppIcons.impact, true, AppColors.settingsIcon),
      const _Badge('100 lbs', Icons.lock_outline, false),
      const _Badge('Zero Waste', Icons.lock_outline, false),
      const _Badge('Community', Icons.lock_outline, false),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          _ImpactHeader(onMenuTap: onMenuTap, onProfileTap: onProfileTap),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                const _GlobalImpactCard(
                  value: '1.2M',
                  unit: 'lbs',
                  message:
                  'Together, the Second Serve community has rescued enough food to feed a small city for a month.',
                ),
                const SizedBox(height: 28),

                const _Heading(
                  title: 'Your Impact Dashboard',
                  subtitle:
                  "See the difference you're making in your community.",
                ),
                const SizedBox(height: 20),

                const _FoodSavedCard(
                  value: '142',
                  unit: 'lbs',
                  message:
                  "You've rescued enough surplus food to provide approximately 118 meals to your local community.",
                ),
                const SizedBox(height: 16),

                _CarbonCard(
                  total: '385',
                  unit: 'kg',
                  progress: 0.75,
                  stats: [
                    _MiniStat(
                      icon: AppIcons.car,
                      color: colors.accentDark,
                      value: '~150km',
                    ),
                    _MiniStat(
                      icon: AppIcons.trees,
                      color: colors.primary,
                      value: '12 Trees',
                    ),
                    _MiniStat(
                      icon: AppIcons.energy,
                      color: colors.accent,
                      value: '~45kWh',
                    ),
                    _MiniStat(
                      icon: AppIcons.water,
                      color: colors.textSecondary,
                      value: '~2k L',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _TreeCard(trees: 12),
                const SizedBox(height: 28),

                const _Heading(title: 'Monthly Progress', size: 24),
                const SizedBox(height: 12),
                const _MonthlyChartCard(
                  labels: ['Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov'],
                  values: [4, 7, 5, 12, 9, 6],
                  selectedIndex: 3,
                ),
                const SizedBox(height: 28),

                _Heading(
                  title: 'Your Rescue Journey',
                  size: 24,
                  actionText: 'View All',
                  onActionTap: onViewAllBadges,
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
                      for (final b in badges)
                        AchievementBadgeCard(
                          title: b.title,
                          icon: b.icon,
                          isUnlocked: b.unlocked,
                          color: b.color,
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
                    onPressed: onShareTap,
                    icon: Icon(AppIcons.share, size: 18),
                    label: Text(
                      'Share My Impact',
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
                    'Inspire others to join the movement!',
                    style: AppTextStyles.caption(context).copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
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
                  padding: const EdgeInsets.only(right: 8, left: 4),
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
            'GLOBAL COMMUNITY IMPACT',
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
            text: 'TOTAL FOOD SAVED',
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
                  text: 'CARBON FOOTPRINT',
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
  final int trees;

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
            text: 'TREE EQUIVALENT',
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$trees',
                style: AppTextStyles.headline(context).copyWith(
                  fontSize: 26,
                  color: colors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'trees planted',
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