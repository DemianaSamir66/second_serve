import 'package:flutter/material.dart';

import 'package:second_serve/core/theme/app_colors.dart';
import 'package:second_serve/core/theme/text_styles.dart';
import 'package:second_serve/core/utils/api_services.dart';
import 'package:second_serve/core/utils/app_regex.dart';
import 'package:second_serve/core/widgets/square_back_button.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();

  // 🔌 الباك: قيم الـ subject
  static const _subjects = [
    'General Inquiry',
    'Report a Problem',
    'Partnership',
    'Feedback',
  ];
  String? _subject;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      // =====================================================================
      // 🔌 الباك: ابعتي الرسالة هنا (مثلاً POST /contact)
      // await ApiServices.sendContactMessage(
      //   name: _name.text.trim(),
      //   email: _email.text.trim(),
      //   phone: _phone.text.trim(),
      //   subject: _subject!,
      //   message: _message.text.trim(),
      // );
      // =====================================================================

      if (!mounted) return;
      _showMessage('Your message has been sent.');
      _formKey.currentState!.reset();
      _name.clear();
      _email.clear();
      _phone.clear();
      _message.clear();
      setState(() => _subject = null);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration(AppColors colors, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodySmall(context).copyWith(
        color: colors.textSecondary,
      ),
      filled: true,
      fillColor: colors.primaryTint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.primary),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: AppTextStyles.bodyMedium(context).copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SquareBackButton(),
              ),
              const SizedBox(height: 8),

              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primaryTint,
                  ),
                  child: Icon(Icons.mail_outline,
                      size: 26, color: colors.primary),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Contact Us',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineLarge(context),
              ),
              const SizedBox(height: 8),
              Text(
                "We'd love to hear from you. Fill out the form below and our "
                    'team will get back to you shortly.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: colors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              // ---------------- الفورم ----------------
              Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Name'),
                      TextFormField(
                        controller: _name,
                        validator: AppRegex.required,
                        textInputAction: TextInputAction.next,
                        decoration: _decoration(colors, 'Your name'),
                      ),

                      _label('Email'),
                      TextFormField(
                        controller: _email,
                        validator: AppRegex.email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _decoration(colors, 'your@email.com'),
                      ),

                      _label('Phone Number'),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration:
                        _decoration(colors, 'Company or Your name'),
                      ),

                      _label('Subject of Request'),
                      DropdownButtonFormField<String>(
                        value: _subject,
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down,
                            color: colors.primary),
                        decoration: _decoration(colors, 'Select an option'),
                        validator: (v) => v == null ? 'Required' : null,
                        items: [
                          for (final s in _subjects)
                            DropdownMenuItem(value: s, child: Text(s)),
                        ],
                        onChanged: (v) => setState(() => _subject = v),
                      ),

                      _label('Message'),
                      TextFormField(
                        controller: _message,
                        validator: AppRegex.required,
                        maxLines: 5,
                        decoration:
                        _decoration(colors, 'How can we help you?'),
                      ),

                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _submit,
                          icon: _loading
                              ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                              : const Icon(Icons.send_outlined, size: 16),
                          label: Text(
                            'Send Message',
                            style: AppTextStyles.label(context).copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.settingsIcon,
                            foregroundColor: colors.onPrimary,
                            disabledBackgroundColor:
                            AppColors.settingsIcon.withValues(alpha: 0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------------- Social ----------------
              const SizedBox(height: 28),
              Text(
                'CONNECT WITH OUR COMMUNITY',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(context).copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🔌 حطي لينكات الحسابات (محتاجة url_launcher)
                  _SocialCircle(icon: Icons.camera_alt_outlined, onTap: () {}),
                  const SizedBox(width: 12),
                  _SocialCircle(icon: Icons.facebook, onTap: () {}),
                  const SizedBox(width: 12),
                  _SocialCircle(icon: Icons.work_outline, onTap: () {}),
                  const SizedBox(width: 12),
                  _SocialCircle(icon: Icons.close, onTap: () {}),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _SocialCircle({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.primaryTint,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppColors.settingsIcon),
        ),
      ),
    );
  }
}