import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'finance_page.dart';
import 'gallery_page.dart';
import 'glass.dart';
import 'login_page.dart';
import 'nav.dart';
import 'pickers.dart';
import 'reminders_page.dart';
import 'services_page.dart';
import 'widgets.dart';
import 'settings_page.dart';

class ManagePage extends StatelessWidget {
  const ManagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final salon = store.salon;
        return Column(
          children: [
            ScreenHeader(
              title: 'مدیریت سالن',
              subtitle: 'ابزارهای کسب‌وکار شما',
              trailingIcon: Icons.settings_outlined,
              onTrailing: () => Navigator.of(context).push(glassRoute(const SettingsPage())),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                physics: const BouncingScrollPhysics(),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFF4A44C4), Color(0xFF332A86)],
                      ),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF4A44C4).withValues(alpha: 0.35),
                            blurRadius: 28,
                            offset: const Offset(0, 12)),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white.withValues(alpha: 0.14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.content_cut_rounded,
                              color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(salon?.name ?? 'سالن من',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: T.h2.copyWith(color: Colors.white)),
                              const SizedBox(height: 3),
                              Text(
                                '${salon?.owner ?? ''} • ${clock(salon?.workStart ?? 540)} تا ${clock(salon?.workEnd ?? 1260)}',
                                style: T.cap.copyWith(fontSize: 10.5, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _editSalon(context),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.14),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: const Icon(Icons.edit_outlined, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionTitle(title: 'ابزارهای سالن'),
                  ToolTile(
                    icon: Icons.design_services_rounded,
                    title: 'خدمات و تعرفه‌ها',
                    subtitle: 'تعریف خدمت، قیمت و زمان انجام',
                    color: C.accent,
                    trailingText: '${fa(store.services.length.toString())} خدمت',
                    onTap: () => Navigator.of(context).push(glassRoute(const ServicesPage())),
                  ),
                  const SizedBox(height: 9),
                  ToolTile(
                    icon: Icons.photo_library_outlined,
                    title: 'گالری نمونه‌کارها',
                    subtitle: 'دسته‌بندی عکس‌ها و انتشار نمونه‌کار',
                    color: C.violet,
                    trailingText: '${fa(store.gallery.length.toString())} نمونه',
                    onTap: () => Navigator.of(context).push(glassRoute(const GalleryPage())),
                  ),
                  const SizedBox(height: 9),
                  ToolTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'مالی و موجودی',
                    subtitle: 'فروش محصولات، تراکنش و هشدار موجودی',
                    color: C.mint,
                    trailingText: store.lowStockCount > 0 ? 'هشدار' : null,
                    onTap: () => Navigator.of(context).push(glassRoute(const FinancePage())),
                  ),
                  const SizedBox(height: 9),
                  ToolTile(
                    icon: Icons.alarm_rounded,
                    title: 'یادآوری نوبت‌ها',
                    subtitle: 'زمان اعلان و آلارم نوبت‌ها',
                    color: C.amber,
                    trailingText: '${fa(store.defaultReminder.toString())} دقیقه',
                    onTap: () => Navigator.of(context).push(glassRoute(const RemindersPage())),
                  ),
                  const SizedBox(height: 20),
                  const SectionTitle(title: 'حساب و تنظیمات'),
                  ToolTile(
                    icon: Icons.backup_outlined,
                    title: 'بکاپ و بازیابی',
                    subtitle: store.autoBackup
                        ? 'بکاپ خودکار هر ۳ روز فعال است'
                        : 'بکاپ خودکار خاموش است',
                    color: C.blue,
                    onTap: () => Navigator.of(context).push(glassRoute(const SettingsPage())),
                  ),
                  const SizedBox(height: 9),
                  ToolTile(
                    icon: Icons.favorite_border_rounded,
                    title: 'درباره ما',
                    subtitle: 'اینستاگرام yazdanmni • ساخته شده با عشق',
                    color: C.rose,
                    onTap: () => Navigator.of(context).push(glassRoute(const AboutPage())),
                  ),
                  const SizedBox(height: 9),
                  ToolTile(
                    icon: Icons.logout_rounded,
                    title: 'خروج از حساب',
                    subtitle: 'داده‌ها روی گوشی باقی می‌ماند',
                    color: C.ink3,
                    onTap: () async {
                      final ok = await confirmSheet(
                        context,
                        title: 'خروج از حساب',
                        message:
                            'اطلاعات سالن روی همین گوشی ذخیره می‌ماند و با ورود مجدد همان ایمیل بازمی‌گردد.',
                        confirmLabel: 'خروج',
                        danger: true,
                      );
                      if (!ok) return;
                      await store.signOut();
                      if (context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          glassRoute(const LoginPage()),
                          (_) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text('آریاشیار • نسخه ۱.۰.۰',
                        style: T.cap.copyWith(fontSize: 10, color: C.ink3)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _editSalon(BuildContext context) {
    Navigator.of(context).push(glassRoute(const SalonEditPage()));
  }
}

class SalonEditPage extends StatefulWidget {
  const SalonEditPage({super.key});

  @override
  State<SalonEditPage> createState() => _SalonEditPageState();
}

class _SalonEditPageState extends State<SalonEditPage> {
  late final _name = TextEditingController(text: AppStore.i.salon?.name ?? '');
  late final _owner = TextEditingController(text: AppStore.i.salon?.owner ?? '');
  late final _phone = TextEditingController(text: AppStore.i.salon?.phone ?? '');
  late final _address = TextEditingController(text: AppStore.i.salon?.address ?? '');
  late int _start = AppStore.i.salon?.workStart ?? 540;
  late int _end = AppStore.i.salon?.workEnd ?? 1260;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: 'اطلاعات سالن',
                subtitle: 'نام، تماس و ساعت کاری',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                  children: [
                    GlassField(label: 'نام سالن', controller: _name),
                    const SizedBox(height: 10),
                    GlassField(label: 'نام مدیر', controller: _owner),
                    const SizedBox(height: 10),
                    GlassField(
                        label: 'شماره تماس',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textAlign: TextAlign.left),
                    const SizedBox(height: 10),
                    GlassField(label: 'آدرس', controller: _address, maxLines: 2),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GlassSelect(
                            label: 'شروع کار',
                            value: clock(_start),
                            onTap: () async {
                              final t = await pickTimeSheet(context, initial: _start);
                              if (t != null) setState(() => _start = t);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassSelect(
                            label: 'پایان کار',
                            value: clock(_end),
                            onTap: () async {
                              final t = await pickTimeSheet(context, initial: _end);
                              if (t != null) setState(() => _end = t);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    GlassButton(
                      label: 'ذخیره',
                      icon: Icons.check_rounded,
                      onPressed: () {
                        final s = AppStore.i.salon;
                        if (s == null) return;
                        s
                          ..name = _name.text.trim()
                          ..owner = _owner.text.trim()
                          ..phone = _phone.text.trim()
                          ..address = _address.text.trim()
                          ..workStart = _start
                          ..workEnd = _end;
                        AppStore.i.saveSalon(s);
                        toast(context, 'اطلاعات سالن ذخیره شد');
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
