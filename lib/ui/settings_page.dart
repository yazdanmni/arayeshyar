import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'icons.dart';
import 'login_page.dart';
import 'nav.dart';
import 'pickers.dart';
import 'reminders_page.dart';
import 'tutorial.dart';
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
                      padding: Layout.page(context),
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
                                    Text(store.email, style: T.cap.copyWith(fontSize: 11.5)),
                                  ],
                                ),
                              ),
                              const IconBadge(
                                  icon: Hi.shieldCheck, color: C.mint, size: 36),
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
                                          style: T.cap.copyWith(fontSize: 11.5),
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
                                      style: T.cap.copyWith(fontSize: 11.5),
                                    ),
                                    const Spacer(),
                                    const AppIcon(Hi.cloudCheck,
                                        size: 16, color: C.mint),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          label: 'ساخت بکاپ همین حالا',
                          icon: Hi.cloudBackup,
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
                                label: 'بازیابی بکاپ',
                                primary: false,
                                height: 46,
                                icon: Hi.restore,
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
                                icon: Hi.history,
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
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(
                                                              horizontal: 8, vertical: 3),
                                                          decoration: BoxDecoration(
                                                            color: Colors.white.withValues(alpha: 0.06),
                                                            borderRadius: BorderRadius.circular(100),
                                                          ),
                                                          child: Text('${fa(b.sizeKb.toString())} کیلوبایت',
                                                              style: T.cap.copyWith(fontSize: 11)),
                                                        ),
                                                        const SizedBox(width: 10),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.end,
                                                            children: [
                                                              Text(jDateFull(b.at),
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow.ellipsis,
                                                                  style: T.body.copyWith(
                                                                      fontSize: 13,
                                                                      fontWeight: FontWeight.w600)),
                                                              const SizedBox(height: 2),
                                                              Text(
                                                                '${fa(b.customers.toString())} مشتری • ${fa(b.appts.toString())} نوبت • ${fa(b.services.toString())} خدمت',
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: T.cap.copyWith(fontSize: 11),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        const AppIcon(Hi.restore,
                                                            size: 16, color: C.accent),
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
                          icon: Hi.alarm,
                          title: 'یادآوری نوبت‌ها',
                          subtitle: '${fa(store.defaultReminder.toString())} دقیقه قبل از نوبت',
                          color: C.amber,
                          onTap: () =>
                              Navigator.of(context).push(glassRoute(const RemindersPage())),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'راهنما و درباره'),
                        ToolTile(
                          icon: Hi.help,
                          title: 'آموزش مرحله‌به‌مرحله',
                          subtitle: 'آشنایی با بخش‌های مختلف اپ',
                          color: C.accent,
                          onTap: () {
                            Navigator.of(context).pop();
                            TutorialRequest.start();
                          },
                        ),
                        const SizedBox(height: 10),
                        ToolTile(
                          icon: Hi.heart,
                          title: 'درباره آرایش یار',
                          subtitle: 'اینستاگرام yazdanmni • ساخته شده با عشق',
                          color: C.rose,
                          onTap: () => Navigator.of(context).push(glassRoute(const AboutPage())),
                        ),
                        const SizedBox(height: 9),
                        ToolTile(
                          icon: Hi.logout,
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
                          child: Text('آرایش یار • نسخه ۱.۰.۰ • کاملاً آفلاین',
                              style: T.cap.copyWith(fontSize: 11, color: C.ink3)),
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
                subtitle: 'آرایش یار، دستیار سالن زیبایی',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: Layout.page(context),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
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
                        child: const AppLogo(size: 86, radius: 26),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('آرایش یار', textAlign: TextAlign.center, style: T.h1),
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
                          Text('آرایش یار چه می‌کند؟', style: T.h3),
                          const SizedBox(height: 8),
                          Text(
                            'آرایش یار یک دستیار کامل و آفلاین برای سالن‌های زیبایی است: مدیریت خدمات و تعرفه‌ها، دفتر مشتریان، تقویم نوبت‌ها با بررسی تداخل، یادآوری با آلارم، مالی و موجودی، گالری نمونه‌کار و بکاپ خودکار. همه داده‌ها روی گوشی خود شما ذخیره می‌شوند و اپ بدون اینترنت کار می‌کند.',
                            style: T.body2.copyWith(fontSize: 12.5, height: 2),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white12, height: 1),
                          const SizedBox(height: 10),
                          _feature(Hi.services, 'خدمات و تعرفه‌های قابل تنظیم'),
                          _feature(Hi.users, 'دفتر مشتریان با سوابق و بدهی'),
                          _feature(Hi.calendarCheck, 'تقویم شمسی و بررسی تداخل نوبت'),
                          _feature(Hi.alarm, 'یادآوری نوبت با آلارم گوشی'),
                          _feature(Hi.wallet, 'مالی، فروش و موجودی'),
                          _feature(Hi.cloudBackup, 'بکاپ خودکار هر ۳ روز'),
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
                            child: const AppIcon(Hi.instagram,
                                color: Colors.white, size: 21),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('اینستاگرام ما', style: T.h3.copyWith(fontSize: 13.5)),
                                Text('\u200E@yazdanmni\u200E', style: T.cap.copyWith(fontSize: 11.5)),
                              ],
                            ),
                          ),
                          const AppIcon(Hi.externalLink, size: 16, color: C.ink3),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('ساخته شده با ',
                            style: T.body2.copyWith(fontSize: 12.5, color: C.ink2)),
                        const AppIcon(Hi.heart, size: 14, color: C.rose),
                        Text(' یزدان منوچهری',
                            style: T.body2.copyWith(
                                fontSize: 12.5, color: C.ink, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text('برای سالن‌های زیبایی ایران',
                          style: T.cap.copyWith(fontSize: 11, color: C.ink3)),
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

  Widget _feature(AppIconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: T.body2.copyWith(fontSize: 12), textAlign: TextAlign.right),
          ),
          const SizedBox(width: 8),
          AppIcon(icon, size: 14, color: C.accent),
        ],
      ),
    );
  }
}
