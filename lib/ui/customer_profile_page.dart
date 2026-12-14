import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'appointment_form_page.dart';
import 'customer_form_page.dart';
import 'glass.dart';
import 'nav.dart';
import 'pickers.dart';
import 'widgets.dart';

class CustomerProfilePage extends StatelessWidget {
  const CustomerProfilePage({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final c = store.customerById(customerId);
        if (c == null) {
          return const Scaffold(
            backgroundColor: C.bg,
            body: Center(child: Text('مشتری یافت نشد', style: T.body2)),
          );
        }
        final visits = store.visitsOf(c.id);
        final spent = store.spentOf(c.id);
        final last = store.lastVisitOf(c.id);
        final history = store.apptsOf(c.id);
        final debt = c.balance > 0 ? c.balance : 0;
        final credit = c.balance < 0 ? -c.balance : 0;
        final tagColor = switch (c.tag) {
          'وفادار' => C.mint,
          'دارای بدهی' => C.amber,
          'غیرفعال' => C.ink3,
          _ => C.accent,
        };

        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'پروفایل مشتری',
                    subtitle: 'سوابق و حساب مشتری',
                    onBack: () => Navigator.pop(context),
                    trailingIcon: Icons.edit_outlined,
                    onTrailing: () =>
                        Navigator.of(context).push(glassRoute(CustomerFormPage(customer: c))),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        GlassPanel(
                          radius: 26,
                          blur: 24,
                          tint: 0.07,
                          borderOpacity: 0.18,
                          padding: const EdgeInsets.all(16),
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [
                              const Color(0xFF4A44C4).withValues(alpha: 0.55),
                              const Color(0xFF2A2470).withValues(alpha: 0.35),
                            ],
                          ),
                          child: Row(
                            children: [
                              Avatar(name: c.name, photo: c.photo, size: 62),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(c.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.h1.copyWith(fontSize: 19)),
                                    const SizedBox(height: 3),
                                    Text(c.phone.isEmpty ? 'بدون شماره' : fa(c.phone),
                                        style: T.cap.copyWith(fontSize: 11, color: Colors.white70)),
                                    const SizedBox(height: 6),
                                    StatusPill(label: c.tag, color: tagColor),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _statBox('تعداد مراجعات', '${fa(visits.toString())} بار', C.ink),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _statBox('مجموع خرید', money(spent), C.ink),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(child: _statBox('بستانکاری', money(credit), C.mint)),
                            const SizedBox(width: 9),
                            Expanded(child: _statBox('بدهی', money(debt), C.amber)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (c.note.isNotEmpty)
                          GlassPanel(
                            radius: 20,
                            blur: 18,
                            tint: 0.045,
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const IconBadge(icon: Icons.sticky_note_2_outlined, color: C.violet),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('یادداشت اختصاصی', style: T.h3.copyWith(fontSize: 12.5)),
                                      const SizedBox(height: 3),
                                      Text(c.note,
                                          style: T.cap.copyWith(fontSize: 11, height: 1.9),
                                          textAlign: TextAlign.right),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (last != null) ...[
                          const SizedBox(height: 12),
                          GlassPanel(
                            radius: 20,
                            blur: 18,
                            tint: 0.045,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    StatusPill(label: 'انجام شده', color: C.mint),
                                    const Spacer(),
                                    Text('آخرین مراجعه: ${jDateFull(last.dateTime)}',
                                        style: T.h3.copyWith(fontSize: 12.5)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  last.note.isEmpty
                                      ? '${last.serviceName} • ${money(last.price)} تومان'
                                      : last.note,
                                  style: T.cap.copyWith(fontSize: 11, height: 1.9),
                                  textAlign: TextAlign.right,
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        SectionTitle(
                          title: 'سوابق مشتری',
                          action: '${fa(history.length.toString())} مورد',
                        ),
                        if (history.isEmpty)
                          EmptyState(
                            icon: Icons.history_rounded,
                            title: 'سابقه‌ای ثبت نشده',
                            subtitle: 'با ثبت اولین نوبت، سوابق این مشتری ساخته می‌شود.',
                          )
                        else
                          ...history.take(20).map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _HistoryTile(
                                  appt: a,
                                  onTap: () => Navigator.of(context).push(
                                    glassRoute(AppointmentFormPage(appointment: a)),
                                  ),
                                ),
                              )),
                        const SizedBox(height: 12),
                        GlassButton(
                          label: 'ثبت نوبت برای این مشتری',
                          icon: Icons.add_rounded,
                          onPressed: () => Navigator.of(context).push(
                            glassRoute(AppointmentFormPage()),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GlassButton(
                          label: 'حذف مشتری',
                          primary: false,
                          color: C.rose,
                          onPressed: () async {
                            final ok = await confirmSheet(
                              context,
                              title: 'حذف مشتری',
                              message:
                                  'پروفایل ${c.name} و نوبت‌های مرتبط با او حذف می‌شود. این کار قابل بازگشت نیست.',
                              confirmLabel: 'حذف قطعی',
                              danger: true,
                            );
                            if (!ok) return;
                            store.deleteCustomer(c.id);
                            if (context.mounted) Navigator.pop(context);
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
      },
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return GlassPanel(
      radius: 18,
      blur: 16,
      tint: 0.045,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: T.cap.copyWith(fontSize: 10.5)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: T.body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.appt, this.onTap});

  final Appt appt;
  final VoidCallback? onTap;

  IconData get _icon => switch (appt.serviceName) {
        final s when s.contains('رنگ') => Icons.palette_outlined,
        final s when s.contains('ناخن') => Icons.back_hand_outlined,
        final s when s.contains('میکاپ') => Icons.auto_awesome_outlined,
        _ => Icons.content_cut_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 18,
      blur: 16,
      tint: 0.045,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon: _icon, color: appt.status.color, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(appt.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.h3.copyWith(fontSize: 13)),
                const SizedBox(height: 2),
                Text('${jDate(appt.dateTime)} • ساعت ${clock(appt.start)}',
                    style: T.cap.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(label: appt.status.label, color: appt.status.color),
              const SizedBox(height: 4),
              Text(appt.price == 0 ? '—' : money(appt.price),
                  style: T.cap.copyWith(fontSize: 9.5), textAlign: TextAlign.left),
            ],
          ),
        ],
      ),
    );
  }
}
