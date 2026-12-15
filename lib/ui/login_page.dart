import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'icons.dart';
import 'nav.dart';
import 'onboarding_page.dart';
import 'shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final mail = _email.text.trim();
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail);
    if (!valid) {
      setState(() => _error = 'یک ایمیل معتبر وارد کنید');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AppStore.i.signIn(mail);
      if (!mounted) return;
      if (res.restored && res.backup != null) {
        await _showRestored(res.backup!);
      } else if (res.isNew) {
        toast(context, 'حساب جدید ساخته شد؛ سالن خود را ثبت کنید.');
      } else if (res.backup != null) {
        toast(context, 'داده‌های این ایمیل روی گوشی موجود بود.');
      }
      if (!mounted) return;
      final next = AppStore.i.hasSalon ? const Shell() : const OnboardingPage();
      Navigator.of(context).pushReplacement(glassRoute(next));
    } catch (e) {
      if (mounted) setState(() => _error = 'ورود ناموفق بود، دوباره تلاش کنید');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showRestored(BackupInfo b) {
    return showGlassSheet<void>(
      context: context,
      dismissible: false,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: C.mint.withValues(alpha: 0.16),
              border: Border.all(color: C.mint.withValues(alpha: 0.35)),
            ),
            child: const AppIcon(Hi.cloudCheck, color: C.mint, size: 24),
          ),
          const SizedBox(height: 12),
          Text('بکاپ پیدا شد و بازیابی شد', style: T.h2, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            'برای این ایمیل یک نسخه پشتیبان روی گوشی وجود داشت و اطلاعات سالن بازگردانی شد.',
            style: T.cap.copyWith(height: 1.8),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _row('تاریخ بکاپ', jDateFull(b.at)),
          _row('تعداد مشتری', '${fa(b.customers.toString())} نفر'),
          _row('تعداد نوبت', '${fa(b.appts.toString())} نوبت'),
          _row('تعداد خدمات', '${fa(b.services.toString())} خدمت'),
          const SizedBox(height: 16),
          GlassButton(label: 'ورود به سالن', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: T.cap),
          const Spacer(),
          Text(value, style: T.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            return SingleChildScrollView(
              padding: Layout.page(context, top: 26, bottom: 26),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
                child: IntrinsicHeight(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 18),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.24),
                              Colors.white.withValues(alpha: 0.05),
                            ],
                          ),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
                        ),
                        child: const AppLogo(size: 80, radius: 24),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('آرایش یار', textAlign: TextAlign.center, style: T.h1.copyWith(fontSize: 27)),
                    const SizedBox(height: 6),
                    Text('مدیریت سالن، بدون اینترنت',
                        textAlign: TextAlign.center, style: T.cap.copyWith(fontSize: 12.5)),
                    const SizedBox(height: 28),
                    GlassPanel(
                      radius: 26,
                      blur: 26,
                      tint: 0.07,
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('ورود با ایمیل', style: T.h2),
                            const SizedBox(height: 4),
                            Text(
                              'با ایمیل خود وارد شوید. بکاپ‌ها به همین ایمیل گره خورده‌اند؛ اگر بکاپی برای این ایمیل باشد، به‌طور خودکار بازیابی می‌شود.',
                              style: T.cap.copyWith(height: 1.9),
                            ),
                            const SizedBox(height: 18),
                            GlassField(
                              label: 'ایمیل',
                              hint: 'name@example.com',
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textAlign: TextAlign.left,
                              prefix: const AppIcon(Hi.mail, size: 16, color: C.ink3),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const AppIcon(Hi.info, size: 14, color: C.rose),
                                  const SizedBox(width: 6),
                                  Text(_error!,
                                      style: T.cap.copyWith(color: C.rose, fontSize: 12)),
                                ],
                              ),
                            ],
                            const SizedBox(height: 18),
                            GlassButton(
                              label: 'ورود به سالن',
                              loading: _loading,
                              icon: Hi.login,
                              onPressed: _loading ? null : _submit,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const AppIcon(Hi.lock, size: 12, color: C.ink3),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'اطلاعات شما فقط روی همین گوشی ذخیره می‌شود',
                                    style: T.cap.copyWith(fontSize: 11.5),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 22),
                    Center(
                      child: Column(
                        children: [
                          Text('ورود فقط یک‌بار انجام می‌شود و نشست شما ذخیره می‌ماند',
                              style: T.cap.copyWith(fontSize: 11.5), textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          Text('نسخه ۱.۰.۰',
                              style: T.cap.copyWith(fontSize: 11, color: C.ink3.withValues(alpha: 0.7))),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
