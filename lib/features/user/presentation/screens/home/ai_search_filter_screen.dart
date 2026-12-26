import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';

class AiSearchTag {
  final String label;
  final IconData icon;
  final Color color;

  const AiSearchTag({
    required this.label,
    required this.icon,
    required this.color,
  });
}

class AiSearchBox extends StatefulWidget {
  final String initialQuery;
  final List<AiSearchTag> initialTags;
  final ValueChanged<String>? onSubmitted;
  final void Function(double? minPrice, double? maxPrice, double? maxKm)?
  onFiltersChanged;

  const AiSearchBox({
    super.key,
    this.initialQuery = '',
    this.initialTags = const [],
    this.onSubmitted,
    this.onFiltersChanged,
  });

  @override
  State<AiSearchBox> createState() => _AiSearchBoxState();
}

class _AiSearchBoxState extends State<AiSearchBox> {
  late final TextEditingController _query;
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _distance = TextEditingController();
  late List<AiSearchTag> _tags;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _tags = List.of(widget.initialTags);
  }

  @override
  void dispose() {
    _query.dispose();
    _min.dispose();
    _max.dispose();
    _distance.dispose();
    super.dispose();
  }

  void _notifyFilters() {
    widget.onFiltersChanged?.call(
      double.tryParse(_min.text),
      double.tryParse(_max.text),
      double.tryParse(_distance.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.navBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primaryTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.aiSearch, size: 14, color: colors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'ai_search_badge'.tr(),
                        style: AppTextStyles.caption(context).copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    'ai_search_parsed'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(context).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(AppIcons.search, size: 22, color: colors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _query,
                    onTap: () {
                      if (!_expanded) setState(() => _expanded = true);
                    },
                    onSubmitted: widget.onSubmitted,
                    textInputAction: TextInputAction.search,
                    style: AppTextStyles.bodyMedium(context),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: 'ai_search_hint'.tr(),
                      hintStyle: AppTextStyles.bodyMedium(context).copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _expanded
                          ? colors.primary
                          : AppColors.buttonSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppIcons.filter,
                      size: 20,
                      color: _expanded ? colors.onPrimary : colors.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (_tags.isNotEmpty) ...[
              Divider(height: 24, color: colors.navBorder),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'ai_search_matched'.tr(),
                    style: AppTextStyles.caption(context).copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final tag in _tags)
                    _TagChip(
                      tag: tag,
                      onRemove: () => setState(() => _tags.remove(tag)),
                    ),
                ],
              ),
            ],
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(
                  children: [
                    _FilterCard(
                      title: 'ai_search_price_range'.tr(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _LabeledField(
                              label: 'ai_search_min'.tr(),
                              controller: _min,
                              prefix: 'currency_egp'.tr(),
                              onChanged: (_) => _notifyFilters(),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 14),
                            child: Text('—',
                                style: TextStyle(
                                    color: colors.textSecondary)),
                          ),
                          Expanded(
                            child: _LabeledField(
                              label: 'ai_search_max'.tr(),
                              controller: _max,
                              prefix: 'currency_egp'.tr(),
                              onChanged: (_) => _notifyFilters(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _FilterCard(
                      title: 'ai_search_distance'.tr(),
                      child: _LabeledField(
                        label: 'ai_search_max_distance'.tr(),
                        controller: _distance,
                        leadingIcon: AppIcons.location,
                        suffix: 'unit_km'.tr(),
                        onChanged: (_) => _notifyFilters(),
                      ),
                    ),
                  ],
                ),
              )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final AiSearchTag tag;
  final VoidCallback onRemove;

  const _TagChip({required this.tag, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tag.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tag.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tag.icon, size: 12, color: tag.color),
          const SizedBox(width: 4),
          Text(
            tag.label,
            style: AppTextStyles.caption(context).copyWith(
              color: tag.color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(AppIcons.close, size: 12, color: tag.color),
          ),
        ],
      ),
    );
  }
}

class _FilterCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.navBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.label(context).copyWith(
              color: colors.accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;
  final IconData? leadingIcon;
  final ValueChanged<String>? onChanged;

  const _LabeledField({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
    this.leadingIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label(context).copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.inputFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.navBorder),
          ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 20, color: colors.primary),
                const SizedBox(width: 8),
              ],
              if (prefix != null) ...[
                Text(
                  prefix!,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  style: AppTextStyles.subtitle(context),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (suffix != null)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    suffix!,
                    style: AppTextStyles.label(context).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}