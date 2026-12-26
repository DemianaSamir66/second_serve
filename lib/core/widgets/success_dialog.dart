
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';

class SuccessDialog extends StatelessWidget {
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  const SuccessDialog({
    super.key,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.check_rounded,
  });

  static Future<void> show(
      BuildContext context, {
        String? title,
        String? message,
        String? actionLabel,
        VoidCallback? onAction,
        IconData icon = Icons.check_rounded,
      }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => SuccessDialog(
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        icon: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF176B35),
              ),
              child: Icon(
                icon,
                size: 38,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              title ?? 'payment_success_title'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headline(context).copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              message ?? 'payment_success_description'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall(context).copyWith(
                color: colors.textSecondary,
                height: 1.5,
                fontSize: 14,
              ),
            ),

            if (actionLabel != null) ...[
              const SizedBox(height: 20),

              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  Navigator.of(context).pop();
                  onAction?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    actionLabel!,
                    style: AppTextStyles.label(context).copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
