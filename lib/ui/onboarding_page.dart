import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'login_page.dart';
import 'nav.dart';
import 'pickers.dart';
import 'shell.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _name = TextEditingController();
  final _owner = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  int _start = 9 * 60;
  int _end = 21 * 60;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _owner.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _owner.text.trim().isEmpty) {
      setState(() => _error = 'نام سالن و نام مدیر الزامی است');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await AppStore.i.saveSalon(Salon(
      name: _name.text.trim(),
      owner: _owner.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      workStart: _start,
      workEnd: _end,
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(glassRoute(const Shell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.logout_rounded,
                      size: 40,
                      onTap: () async {
                        await AppStore.i.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            glassRoute(const LoginPage()),
                            (_) => false,
                          );
                        }
                      },
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('ساخت سالن', style: T.h1),
                        Text('اول سالن، بعد ابزارها', style: T.cap),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                GlassPanel(
                  radius: 26,
                  blur: 24,
                  tint: 0.07,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                  colors: [Color(0xFF5B58C8), Color(0xFF423CA8)]),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                            child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('اطلاعات سالن', style: T.h2),
                                Text('این اطلاعات در فاکتورها و پروفایل استفاده می‌شود',
                                    style: T.cap.copyWith(fontSize: 10.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      GlassField(label: 'نام سالن *', hint: 'مثلاً سالن آیینه', controller: _name),
                      const SizedBox(height: 10),
                      GlassField(label: 'نام مدیر *', hint: 'مثلاً سارا امیری', controller: _owner),
                      const SizedBox(height: 10),
                      GlassField(
                        label: 'شماره تماس',
                        hint: '۰۹۱۲ ۰۰۰ ۰۰۰۰',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                      GlassField(
                        label: 'آدرس',
                        hint: 'شهر، خیابان، پلاک',
                        controller: _address,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 18),
                      Text('ساعت کاری سالن', style: T.h3),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: GlassSelect(
                              label: 'شروع کار',
                              value: clock(_start),
                              icon: Icons.wb_sunny_outlined,
                              onTap: () async {
                                final t = await pickTimeSheet(context, initial: _start, title: 'ساعت شروع');
                                if (t != null) setState(() => _start = t);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GlassSelect(
                              label: 'پایان کار',
                              value: clock(_end),
                              icon: Icons.nightlight_outlined,
                              onTap: () async {
                                final t = await pickTimeSheet(context, initial: _end, title: 'ساعت پایان');
                                if (t != null) setState(() => _end = t);
                              },
                            ),
                          ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: T.cap.copyWith(color: C.rose, fontSize: 11.5)),
                      ],
                      const SizedBox(height: 20),
                      GlassButton(
                        label: 'ساخت سالن و شروع',
                        loading: _saving,
                        icon: Icons.arrow_back_rounded,
                        onPressed: _saving ? null : _save,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassPanel(
                  radius: 20,
                  blur: 16,
                  tint: 0.04,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('بعد از ساخت سالن می‌توانید:', style: T.h3),
                      const SizedBox(height: 10),
                      _step('۱', 'خدمات و تعرفه‌ها را تعریف کنید'),
                      _step('۲', 'مشتریان را ثبت کنید'),
                      _step('۳', 'نوبت بگیرید و تداخل‌ها را بررسی کنید'),
                      _step('۴', 'یادآوری و بکاپ خودکار را روشن نگه دارید'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _step(String n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: C.accent.withValues(alpha: 0.14),
              border: Border.all(color: C.accent.withValues(alpha: 0.25)),
            ),
            child: Text(n, style: T.cap.copyWith(fontSize: 9.5, color: C.accent)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: T.body2.copyWith(fontSize: 12))),
        ],
      ),
    );
  }
}
