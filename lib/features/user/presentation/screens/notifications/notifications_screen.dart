import 'package:flutter/material.dart';

import 'package:second_serve/core/constants/app_icons.dart';
import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/widgets/notification_card.dart';
import 'package:second_serve/features/user/data/models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSettingsTap;

  const NotificationsScreen({super.key, this.onBack, this.onSettingsTap});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ===========================================================================
  // 🔌 الباك (1): هنا بتجيبي الإشعارات
  // ارجعي List<NotificationModel> من الـ response.
  // ===========================================================================
  Future<List<NotificationModel>> _fetchNotifications() async {
    // لما الـ endpoint يجهز، فكّي التعليق وعدّلي اسم المفتاح:
    //
    // final token = ...; // 🔌 هاتي الـ token من AuthStorage (حسب الـ method اللي عندكم)
    // final data = await ApiServices.getNotifications(token: token);
    // final list = (data['notifications'] ?? []) as List; // 🔌 اسم المفتاح حسب الباك
    // return list
    //     .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
    //     .toList();
    // داتا مؤقته
    return [
      NotificationModel(
        id: '1',
        title: 'New Donation Available',
        body: 'A new food donation is available near your organization.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        isRead: false,
      ),
    ];
    return []; // لحد ما يجهز: الشاشة بتعرض "No notifications yet"
  }

  // ===========================================================================
  // 🔌 الباك (2): علامة "مقروء" لما المستخدم يدوس على إشعار
  // ===========================================================================
  Future<void> _markAsRead(NotificationModel n) async {
    if (n.isRead) return;

    // 🔌 ابعتي PATCH /notifications/:id/read هنا:
    // await ApiServices.markNotificationRead(token: token, id: n.id);

    // بعدين حدّثي الشاشة محلياً:
    // setState(() {
    //   final i = _items.indexOf(n);
    //   _items[i] = NotificationModel(
    //     id: n.id, title: n.title, body: n.body,
    //     createdAt: n.createdAt, isRead: true,
    //   );
    // });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _fetchNotifications();
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------- مساعدات التاريخ ----------

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// الوقت اللي فوق على اليمين (10min)
  String _shortAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}min';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  /// السطر اللي تحت (10 min ago / Yesterday)
  String _metaLabel(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (_isSameDay(date, now)) {
      return diff.inHours == 1 ? '1 hour ago' : '${diff.inHours} hours ago';
    }
    if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    return '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final now = DateTime.now();
    final today = _items.where((n) => _isSameDay(n.createdAt, now)).toList();
    final yesterday = _items
        .where((n) =>
        _isSameDay(n.createdAt, now.subtract(const Duration(days: 1))))
        .toList();
    final earlier = _items
        .where((n) => !today.contains(n) && !yesterday.contains(n))
        .toList();

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          _NotificationsHeader(
            onBack: widget.onBack,
            onSettingsTap: widget.onSettingsTap,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? _Message(
              text: _error!,
              actionLabel: 'Try again',
              onAction: _load,
            )
                : _items.isEmpty
                ? RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  _Message(text: 'No notifications yet'),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding:
                const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  ..._section('Today', today),
                  ..._section('Yesterday', yesterday),
                  ..._section('Earlier', earlier),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(String title, List<NotificationModel> list) {
    if (list.isEmpty) return const [];

    final colors = AppColors.of(context);

    return [
      Row(
        children: [
          Text(
            title,
            style: AppTextStyles.bodyMedium(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: colors.border, height: 1)),
        ],
      ),
      const SizedBox(height: 12),
      for (final n in list) ...[
        NotificationCard(
          icon: AppIcons.notification,
          title: n.title,
          body: n.body,
          time: _shortAgo(n.createdAt),
          meta: _metaLabel(n.createdAt),
          isRead: n.isRead,
          onTap: () => _markAsRead(n),
        ),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 12),
    ];
  }
}

class _Message extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.notification, size: 40, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context).copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _NotificationsHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSettingsTap;

  const _NotificationsHeader({this.onBack, this.onSettingsTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  onPressed: onBack,
                  icon: Icon(AppIcons.back, color: colors.textPrimary),
                ),
              ),
              Text(
                'Notification',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  onPressed: onSettingsTap,
                  icon: Icon(AppIcons.settings, color: colors.link),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}