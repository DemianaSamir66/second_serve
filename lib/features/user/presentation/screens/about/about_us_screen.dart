import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_assets.dart';
import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';

import '../../widgets/app_drawer.dart';


class AboutUsScreen extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onButtonTap;
  final String buttonLabel;

  const AboutUsScreen({
    super.key,
    this.onMenuTap,
    this.onProfileTap,
    this.onButtonTap,
    this.buttonLabel = 'Launch',
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deepGreen = isDark ? colors.navSelected : AppColors.settingsIcon;
    final buttonColor = isDark ? colors.primary : AppColors.settingsIcon;

    return Scaffold(
      backgroundColor: colors.background,
      drawer: const AppDrawer(selected: DrawerDestination.about),
      body: Column(
        children: [
          _AboutHeader(onMenuTap: onMenuTap, onProfileTap: onProfileTap),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: AspectRatio(
                    aspectRatio: 375 / 256,
                    child: Image.asset(
                      AppAssets.aboutUs,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => ColoredBox(
                        color: colors.inputFill,
                        child: Icon(
                          AppIcons.image,
                          size: 40,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                Text(
                  'Rescuing Food, Feeding Community',
                  style: AppTextStyles.headline(context).copyWith(
                    fontSize: 28,
                    height: 1.2,
                    color: deepGreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'We are dedicated to reducing food waste by connecting '
                      'restaurants with surplus food to local communities in need. '
                      'Together, we create a sustainable future where no good food '
                      'goes to waste and everyone has access to nutritious meals.',
                  style: AppTextStyles.body(context).copyWith(
                    fontSize: 16,
                    height: 1.6,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 28),

                _ValueCard(
                  icon: Icons.eco_outlined,
                  title: 'Sustainability',
                  description: 'Reducing waste for a better planet.',
                  color: deepGreen,
                ),
                const SizedBox(height: 16),
                _ValueCard(
                  icon: AppIcons.handshake,
                  title: 'Community',
                  description: 'Connecting neighbors through sharing.',
                  color: deepGreen,
                ),
                const SizedBox(height: 16),
                _ValueCard(
                  icon: Icons.public,
                  title: 'Impact',
                  description: 'Measurable change in food security.',
                  color: deepGreen,
                ),
                const SizedBox(height: 28),

                SizedBox(
                  height: 72,
                  child: Material(
                    color: buttonColor,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onButtonTap ?? () {},
                      child: Center(
                        child: Text(
                          buttonLabel,
                          style: AppTextStyles.label(context).copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

class _AboutHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfileTap;

  const _AboutHeader({this.onMenuTap, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: Icon(AppIcons.menu, color: colors.textPrimary),
              ),
              Expanded(
                child: Text(
                  'Second serve',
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

class _ValueCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.navBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
            ),
            child: Icon(icon, size: 30, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.title(context).copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(context).copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}