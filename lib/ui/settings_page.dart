import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'login_page.dart';
import 'nav.dart';
import 'pickers.dart';
import 'reminders_page.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'تنظیمات',
                    subtitle: 'حساب، بکاپ و درباره اپ',
                    onBack: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        GlassPanel(
                          radius: 22,
                          blur: 20,
                          tint: 0.06,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Avatar(name: store.salon?.owner ?? 'مدیر', size: 46),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(store.salon?.name ?? 'سالن من',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.h3.copyWith(fontSize: 13.5)),
                                    Text(store.email, style: T.cap.copyWith(fontSize: 10.5)),
                                  ],
                                ),
                              ),
                              const IconBadge(
                                  icon: Icons.verified_user_outlined, color: C.mint, size: 36),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'بکاپ و بازیابی'),
                        GlassPanel(
                          radius: 22,
                          blur: 20,
                          tint: 0.06,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Switch.adaptive(
                                    value: store.autoBackup,
                                    activeTrackColor: C.accent.withValues(alpha: 0.6),
                                    activeThumbColor: Colors.white,
                                    onChanged: (v) async {
                                      await store.setAutoBackup(v);
                                      if (context.mounted) {
                                        toast(context,
                                            v ? 'بکاپ خودکار روشن شد (هر ۳ روز)' : 'بکاپ خودکار خاموش شد');
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('بکاپ خودکار', style: T.h3.copyWith(fontSize: 13.5)),
                                        Text(
                                          store.autoBackup
                                              ? 'هر ۳ روز یک‌بار از داده‌ها نسخه پشتیبان ساخته می‌شود'
                                              : 'بکاپ خودکار غیرفعال است',
                                          style: T.cap.copyWith(fontSize: 10.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(color: Colors.white12, height: 16),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Text(
                                      store.lastBackupAt == null
                                          ? 'هنوز بکاپی ساخته نشده'
                                          : 'آخرین بکاپ: ${jDateFull(store.lastBackupAt!)}',
                                      style: T.cap.copyWith(fontSize: 10.5),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.cloud_done_outlined,
                                        size: 15, color: C.mint),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          label: 'ساخت بکاپ همین حالا',
                          icon: Icons.backup_outlined,
                          height: 48,
                          onPressed: () async {
                            final b = await store.backupNow();
                            if (!context.mounted) return;
                            toast(context,
                                b == null ? 'بکاپ ناموفق بود' : 'بکاپ ساخته شد (${b.sizeKb} کیلوبایت)',
                                error: b == null);
                          },
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton(
                                label: 'بازیابی آخرین بکاپ',
                                primary: false,
                                height: 46,
                                icon: Icons.restore_rounded,
                                onPressed: () async {
                                  final ok = await confirmSheet(
                                    context,
                                    title: 'بازیابی بکاپ',
                                    message:
                                        'داده‌های فعلی با آخرین نسخه پشتیبان جایگزین می‌شوند. ادامه می‌دهید؟',
                                    confirmLabel: 'بازیابی',
                                  );
                                  if (!ok) return;
                                  final done = await store.restoreLatest();
                                  if (context.mounted) {
                                    toast(context,
                                        done ? 'بکاپ بازیابی شد' : 'بکاپی برای بازیابی وجود ندارد',
                                        error: !done);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: GlassButton(
                                label: 'لیست بکاپ‌ها',
                                primary: false,
                                height: 46,
                                icon: Icons.history_rounded,
                                onPressed: () async {
                                  final list = await store.backups();
                                  if (!context.mounted) return;
                                  if (list.isEmpty) {
                                    toast(context, 'بکاپی موجود نیست', error: true);
                                    return;
                                  }
                                  showGlassSheet<void>(
                                    context: context,
                                    builder: (ctx) => Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('نسخه‌های پشتیبان', style: T.h2),
                                        const SizedBox(height: 4),
                                        Text('${fa(list.length.toString())} نسخه روی این گوشی',
                                            style: T.cap),
                                        const SizedBox(height: 12),
                                        ConstrainedBox(
                                          constraints: BoxConstraints(
                                              maxHeight:
                                                  MediaQuery.of(ctx).size.height * 0.45),
                                          child: SingleChildScrollView(
                                            child: Column(
                                              children: list.map((b) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(bottom: 8),
                                                  child: GlassPanel(
                                                    radius: 16,
                                                    blur: 12,
                                                    tint: 0.04,
                                                    padding: const EdgeInsets.symmetric(
                                                        horizontal: 12, vertical: 10),
                                                    onTap: () async {
                                                      final ok = await confirmSheet(
                                                        ctx,
                                                        title: 'بازیابی این نسخه',
                                                        message:
                                                            'داده‌های فعلی با این نسخه جایگزین می‌شود.',
                                                        confirmLabel: 'بازیابی',
                                                      );
                                                      if (!ok) return;
                                                      final done = await store.restoreFrom(b);
                                                      if (ctx.mounted) Navigator.pop(ctx);
                                                      if (context.mounted) {
                                                        toast(context,
                                                            done
                                                                ? 'بکاپ بازیابی شد'
                                                                : 'بازیابی ناموفق بود',
                                                            error: !done);
                                                      }
                                                    },
                                                    child: Row(
                                                      children: [
                                                        Text('${b.sizeKb} KB',
                                                            style: T.cap.copyWith(fontSize: 9.5)),
                                                        const Spacer(),
                                                        Text(jDateFull(b.at),
                                                            style: T.body.copyWith(
                                                                fontSize: 12,
                                                                fontWeight: FontWeight.w600)),
                                                        const SizedBox(width: 8),
                                                        const Icon(Icons.restore_rounded,
                                                            size: 15, color: C.accent),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'اعلان و یادآوری'),
                        ToolTile(
                          icon: Icons.alarm_rounded,
                          title: 'یادآوری نوبت‌ها',
                          subtitle: '${fa(store.defaultReminder.toString())} دقیقه قبل از نوبت',
                          color: C.amber,
                          onTap: () =>
                              Navigator.of(context).push(glassRoute(const RemindersPage())),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'درباره'),
                        ToolTile(
                          icon: Icons.favorite_border_rounded,
                          title: 'درباره آریاشیار',
                          subtitle: 'اینستاگرام yazdanmni • ساخته شده با عشق یزدان منوچهری',
                          color: C.rose,
                          onTap: () => Navigator.of(context).push(glassRoute(const AboutPage())),
                        ),
                        const SizedBox(height: 9),
                        ToolTile(
                          icon: Icons.logout_rounded,
                          title: 'خروج از حساب',
                          subtitle: 'داده‌ها روی گوشی می‌مانند',
                          color: C.ink3,
                          onTap: () async {
                            final ok = await confirmSheet(
                              context,
                              title: 'خروج از حساب',
                              message:
                                  'با ورود مجدد همین ایمیل، اطلاعات سالن بازمی‌گردد. داده‌ها حذف نمی‌شوند.',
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
                        const SizedBox(height: 20),
                        Center(
                          child: Text('آریاشیار • نسخه ۱.۰.۰ • کاملاً آفلاین',
                              style: T.cap.copyWith(fontSize: 10, color: C.ink3)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _openInstagram(BuildContext context) async {
    final uri = Uri.parse('https://instagram.com/yazdanmni');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      if (context.mounted) toast(context, 'باز کردن اینستاگرام ممکن نشد', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: 'درباره ما',
                subtitle: 'آریاشیار، دستیار سالن زیبایی',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF4B44C9), Color(0xFF8B5BD6)],
                          ),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                          boxShadow: [
                            BoxShadow(
                                color: C.accent.withValues(alpha: 0.4),
                                blurRadius: 34,
                                spreadRadius: 1),
                          ],
                        ),
                        child: const Icon(Icons.content_cut_rounded,
                            color: Colors.white, size: 36),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('آریاشیار', textAlign: TextAlign.center, style: T.h1),
                    const SizedBox(height: 4),
                    Text('نسخه ۱.۰.۰ • کاملاً آفلاین',
                        textAlign: TextAlign.center, style: T.cap),
                    const SizedBox(height: 20),
                    GlassPanel(
                      radius: 22,
                      blur: 20,
                      tint: 0.05,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('آریاشیار چه می‌کند؟', style: T.h3),
                          const SizedBox(height: 8),
                          Text(
                            'آریاشیار یک دستیار کامل و آفلاین برای سالن‌های زیبایی است: مدیریت خدمات و تعرفه‌ها، دفتر مشتریان، تقویم نوبت‌ها با بررسی تداخل، یادآوری با آلارم، مالی و موجودی، گالری نمونه‌کار و بکاپ خودکار. همه داده‌ها روی گوشی خود شما ذخیره می‌شوند و اپ بدون اینترنت کار می‌کند.',
                            style: T.body2.copyWith(fontSize: 12, height: 2),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white12, height: 1),
                          const SizedBox(height: 10),
                          _feature(Icons.design_services_rounded, 'خدمات و تعرفه‌های قابل تنظیم'),
                          _feature(Icons.people_alt_outlined, 'دفتر مشتریان با سوابق و بدهی'),
                          _feature(Icons.event_available_rounded, 'تقویم شمسی و بررسی تداخل نوبت'),
                          _feature(Icons.alarm_rounded, 'یادآوری نوبت با آلارم گوشی'),
                          _feature(Icons.account_balance_wallet_outlined, 'مالی، فروش و موجودی'),
                          _feature(Icons.backup_outlined, 'بکاپ خودکار هر ۳ روز'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassPanel(
                      radius: 22,
                      blur: 20,
                      tint: 0.06,
                      borderOpacity: 0.18,
                      padding: const EdgeInsets.all(16),
                      onTap: () => _openInstagram(context),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFF9CE34), Color(0xFFEE2A7B), Color(0xFF6228D7)],
                              ),
                            ),
                            child: const Icon(Icons.camera_alt_outlined,
                                color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('اینستاگرام ما', style: T.h3.copyWith(fontSize: 13.5)),
                                Text('\u200E@yazdanmni\u200E', style: T.cap.copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                          const Icon(Icons.open_in_new_rounded, size: 16, color: C.ink3),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('ساخته شده با ',
                            style: T.body2.copyWith(fontSize: 12, color: C.ink2)),
                        const Icon(Icons.favorite_rounded, size: 14, color: C.rose),
                        Text(' یزدان منوچهری',
                            style: T.body2.copyWith(
                                fontSize: 12, color: C.ink, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text('برای سالن‌های زیبایی ایران',
                          style: T.cap.copyWith(fontSize: 10, color: C.ink3)),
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

  Widget _feature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: T.body2.copyWith(fontSize: 11.5), textAlign: TextAlign.right),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 14, color: C.accent),
        ],
      ),
    );
  }
}
