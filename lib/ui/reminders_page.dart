import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import '../notifications.dart';
import 'appointment_form_page.dart';
import 'glass.dart';
import 'nav.dart';
import 'widgets.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  static const _options = [10, 30, 60, 120, 180];

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final upcoming = store.upcoming.take(10).toList();
        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'یادآوری نوبت‌ها',
                    subtitle: 'اعلان و آلارم نوبت‌ها',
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
                          borderOpacity: 0.16,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              Switch.adaptive(
                                value: store.notificationsEnabled,
                                activeTrackColor: C.accent.withValues(alpha: 0.6),
                                activeThumbColor: Colors.white,
                                onChanged: (v) => store.setNotifications(v),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('اعلان‌های یادآوری', style: T.h3.copyWith(fontSize: 13.5)),
                                    Text(
                                      store.notificationsEnabled
                                          ? 'آلارم روی گوشی زمان‌بندی می‌شود'
                                          : 'اعلان‌ها خاموش است',
                                      style: T.cap.copyWith(fontSize: 10.5),
                                    ),
                                  ],
                                ),
                              ),
                              const IconBadge(
                                  icon: Icons.notifications_active_outlined,
                                  color: C.amber,
                                  size: 38),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton(
                                label: 'اجازه اعلان',
                                primary: false,
                                height: 46,
                                icon: Icons.shield_outlined,
                                onPressed: () async {
                                  final ok = await Notifier.requestPermissions();
                                  if (context.mounted) {
                                    toast(context,
                                        ok ? 'دسترسی اعلان بررسی شد' : 'دسترسی اعلان داده نشد',
                                        error: !ok);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: GlassButton(
                                label: 'اعلان آزمایشی',
                                primary: false,
                                height: 46,
                                icon: Icons.play_circle_outline_rounded,
                                onPressed: () async {
                                  await Notifier.requestPermissions();
                                  await Notifier.showTest();
                                  if (context.mounted) {
                                    toast(context, 'اعلان آزمایشی ارسال شد');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'زمان پیش‌فرض یادآوری'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: _options.map((m) {
                            return GlassChip(
                              label: '${fa(m.toString())} دقیقه قبل',
                              selected: store.defaultReminder == m,
                              onTap: () {
                                store.setDefaultReminder(m);
                                toast(context, 'یادآوری پیش‌فرض ${fa(m.toString())} دقیقه شد');
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        SectionTitle(
                          title: 'نوبت‌های زمان‌بندی‌شده',
                          action: '${fa(upcoming.length.toString())} مورد',
                        ),
                        if (upcoming.isEmpty)
                          EmptyState(
                            icon: Icons.alarm_off_rounded,
                            title: 'نوبت آینده‌ای وجود ندارد',
                            subtitle: 'برای نوبت‌های آینده، اعلان به‌صورت خودکار زمان‌بندی می‌شود.',
                          )
                        else
                          ...upcoming.map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassPanel(
                                  radius: 18,
                                  blur: 16,
                                  tint: 0.045,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  onTap: () => Navigator.of(context)
                                      .push(glassRoute(AppointmentFormPage(appointment: a))),
                                  child: Row(
                                    children: [
                                      Switch.adaptive(
                                        value: a.reminder,
                                        activeTrackColor: C.accent.withValues(alpha: 0.6),
                                        activeThumbColor: Colors.white,
                                        onChanged: (v) {
                                          a.reminder = v;
                                          store.updateAppt(a);
                                        },
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(a.customerName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: T.h3.copyWith(fontSize: 13)),
                                            Text(
                                              '${jDate(a.dateTime)} • ${clock(a.start)} • ${a.serviceName}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: T.cap.copyWith(fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      StatusPill(
                                        label: a.reminder
                                            ? '${fa(a.reminderMin.toString())} دقیقه'
                                            : 'خاموش',
                                        color: a.reminder ? C.mint : C.ink3,
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                        const SizedBox(height: 14),
                        GlassPanel(
                          radius: 18,
                          blur: 16,
                          tint: 0.04,
                          padding: const EdgeInsets.all(13),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline_rounded, size: 15, color: C.ink3),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'یادآوری‌ها کاملاً آفلاین روی گوشی زمان‌بندی می‌شوند. برای ارسال دقیق، دسترسی «اعلان» و «آلارم دقیق» را در تنظیمات اندروید فعال کنید.',
                                  style: T.cap.copyWith(fontSize: 10.5, height: 1.9),
                                ),
                              ),
                            ],
                          ),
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
