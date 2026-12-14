import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'appointment_form_page.dart';
import 'finance_page.dart';
import 'glass.dart';
import 'nav.dart';
import 'reminders_page.dart';
import 'settings_page.dart';
import 'widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onGoTab});

  final ValueChanged<int>? onGoTab;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final now = DateTime.now();
        final todayAppts = store.apptsOn(now);
        final upcoming = store.upcoming.take(3).toList();
        final salon = store.salon;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 140),
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                GlassIconButton(
                  icon: Icons.notifications_none_rounded,
                  size: 42,
                  onTap: () => Navigator.of(context).push(glassRoute(const RemindersPage())),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(glassRoute(const SettingsPage())),
                  child: Avatar(name: salon?.owner ?? 'مدیر', size: 42),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('آریاشیار', style: T.h1.copyWith(fontSize: 21)),
                    const SizedBox(height: 2),
                    Text(jDateFull(now), style: T.cap.copyWith(fontSize: 10.5)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                GlassChip(
                  label: 'امروز',
                  dense: true,
                  selected: true,
                  icon: Icons.wb_sunny_outlined,
                  onTap: () => onGoTab?.call(1),
                ),
                const Spacer(),
                Text('${greeting(now)}، ${salon?.owner.split(' ').first ?? 'دوست عزیز'}!',
                    style: T.h1.copyWith(fontSize: 24)),
              ],
            ),
            const SizedBox(height: 16),
            _HeroCard(
              income: store.monthIncome,
              growth: store.growth,
              month: jMonthTitle(now),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'درآمد امروز',
                    value: money(store.todayIncome),
                    icon: Icons.today_rounded,
                    hint: '${fa(todayAppts.where((a) => a.status == ApptStatus.done).length.toString())} نوبت انجام‌شده',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'هزینه‌های ماه',
                    value: money(store.monthExpense),
                    icon: Icons.receipt_long_rounded,
                    color: C.rose,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'سود خالص',
                    value: money(store.monthProfit),
                    icon: Icons.trending_up_rounded,
                    color: C.mint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassPanel(
              radius: 24,
              blur: 22,
              tint: 0.05,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _legend(C.violet, 'هزینه'),
                      const SizedBox(width: 12),
                      _legend(C.accent, 'درآمد'),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('درآمد و هزینه', style: T.h3.copyWith(fontSize: 14)),
                          Text(jMonthTitle(now), style: T.cap.copyWith(fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 132,
                    width: double.infinity,
                    child: _Chart(data: store.monthSeries),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _miniStat('نوبت‌های ماه', fa(store.monthDoneCount.toString())),
                      const Spacer(),
                      _miniStat('مشتریان', fa(store.totalCustomers.toString())),
                      const Spacer(),
                      _miniStat('نوبت امروز', fa(todayAppts.length.toString())),
                    ],
                  ),
                ],
              ),
            ),
            if (store.lowStockCount > 0) ...[
              const SizedBox(height: 12),
              GlassPanel(
                radius: 18,
                blur: 16,
                tint: 0.05,
                borderOpacity: 0.14,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: () => Navigator.of(context).push(glassRoute(const FinancePage())),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.inventory_2_outlined, color: C.amber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('هشدار موجودی', style: T.h3.copyWith(fontSize: 13)),
                          Text('${fa(store.lowStockCount.toString())} قلم کالا به حد هشدار رسیده',
                              style: T.cap.copyWith(fontSize: 10.5)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_left_rounded, size: 18, color: C.ink3),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SectionTitle(
              title: 'نوبت‌های نزدیک',
              action: 'همه نوبت‌ها',
              onAction: () => onGoTab?.call(1),
            ),
            if (upcoming.isEmpty)
              EmptyState(
                icon: Icons.event_available_rounded,
                title: 'نوبتی ثبت نشده',
                subtitle: 'اولین نوبت امروز را ثبت کنید تا یادآوری هم تنظیم شود.',
                action: 'ثبت نوبت جدید',
                onAction: () => Navigator.of(context).push(glassRoute(const AppointmentFormPage())),
              )
            else
              ...upcoming.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: ApptCard(
                      appt: a,
                      showDate: !sameDay(a.dateTime, DateTime.now()),
                      onTap: () => Navigator.of(context).push(
                        glassRoute(AppointmentFormPage(appointment: a)),
                      ),
                    ),
                  )),
            const SizedBox(height: 8),
            if (todayAppts.isEmpty)
              GlassPanel(
                radius: 20,
                blur: 16,
                tint: 0.04,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const IconBadge(icon: Icons.calendar_today_rounded, color: C.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('امروز نوبتی ندارید', style: T.h3.copyWith(fontSize: 13)),
                          Text('می‌توانید از دکمه + نوبت جدید ثبت کنید',
                              style: T.cap.copyWith(fontSize: 10.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8)],
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: T.cap.copyWith(fontSize: 10)),
      ],
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: T.body.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
        Text(label, style: T.cap.copyWith(fontSize: 9.5)),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.income, required this.growth, required this.month});

  final int income;
  final double growth;
  final String month;

  @override
  Widget build(BuildContext context) {
    final positive = growth >= 0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF4A44C4), Color(0xFF3A2F9B), Color(0xFF2A2470)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20), width: 1),
        boxShadow: [
          BoxShadow(color: const Color(0xFF4A44C4).withValues(alpha: 0.42), blurRadius: 34, offset: const Offset(0, 14)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _FlowPainter())),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome_rounded, size: 10, color: Colors.white70),
                            const SizedBox(width: 4),
                            Text(month, style: T.cap.copyWith(fontSize: 9.5, color: Colors.white70)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text('درآمد ماه جاری',
                          style: T.cap.copyWith(color: Colors.white.withValues(alpha: 0.85), fontSize: 11.5)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text('تومان',
                            style: T.cap.copyWith(color: Colors.white70, fontSize: 11)),
                      ),
                      const SizedBox(width: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          money(income),
                          style: T.display.copyWith(fontSize: 31, color: Colors.white, height: 1.1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (positive ? C.mint : C.rose).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                              color: (positive ? C.mint : C.rose).withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            Icon(positive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                size: 10, color: positive ? C.mint : C.rose),
                            const SizedBox(width: 2),
                            Text('${fa(growth.abs().toStringAsFixed(0))}٪',
                                style: T.cap.copyWith(
                                    fontSize: 9.5,
                                    color: positive ? C.mint : C.rose,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text('نسبت به ماه گذشته',
                          style: T.cap.copyWith(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 16; i++) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = i % 4 == 0 ? 1.1 : 0.6
        ..color = Colors.white.withValues(alpha: 0.03 + (i % 5) * 0.018);
      final path = Path();
      final y0 = h * (0.1 + i * 0.055);
      path.moveTo(-20, y0);
      path.cubicTo(w * 0.28, y0 - h * 0.20, w * 0.55, y0 + h * 0.16, w + 20, y0 - h * 0.14);
      canvas.drawPath(path, p);
    }
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x55A7A6FF), Color(0x00000000)],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.15, h * 0.15), radius: w * 0.55));
    canvas.drawRect(Offset.zero & size, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Chart extends StatelessWidget {
  const _Chart({required this.data});
  final List<({int day, int income, int expense})> data;

  @override
  Widget build(BuildContext context) {
    final hasData = data.any((d) => d.income > 0 || d.expense > 0);
    if (!hasData) {
      return Center(
        child: Text(
          'برای دیدن نمودار، نوبت انجام‌شده یا تراکنش ثبت کنید',
          style: T.cap.copyWith(fontSize: 10.5, color: C.ink3),
          textAlign: TextAlign.center,
        ),
      );
    }
    return CustomPaint(
      painter: _ChartPainter(data),
      size: Size.infinite,
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.data);
  final List<({int day, int income, int expense})> data;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final maxV = data
        .map((d) => math.max(d.income, d.expense))
        .fold<int>(0, (p, e) => math.max(p, e))
        .toDouble();
    final top = maxV <= 0 ? 1.0 : maxV * 1.25;
    const bottomPad = 18.0;
    final chartH = size.height - bottomPad;

    // grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 0.8;
    for (var i = 0; i < 4; i++) {
      final y = chartH * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    List<Offset> points(bool income) {
      final n = data.length;
      final dx = n <= 1 ? 0.0 : size.width / (n - 1);
      return List.generate(n, (i) {
        final v = (income ? data[i].income : data[i].expense).toDouble();
        final x = dx * i;
        final y = chartH - (v / top) * (chartH - 6);
        return Offset(x, y.clamp(0, chartH));
      });
    }

    Path smooth(List<Offset> pts) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 0; i < pts.length - 1; i++) {
        final p0 = pts[i];
        final p1 = pts[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }
      return path;
    }

    final incomePts = points(true);
    final expensePts = points(false);

    // income fill
    final fillPath = smooth(incomePts)
      ..lineTo(size.width, chartH)
      ..lineTo(0, chartH)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            C.accent.withValues(alpha: 0.28),
            C.accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, chartH)),
    );

    // expense line
    canvas.drawPath(
      smooth(expensePts),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(colors: [Color(0xFFB98CFF), Color(0xFF7A5BD6)])
            .createShader(Rect.fromLTWH(0, 0, size.width, chartH)),
    );

    // income line
    canvas.drawPath(
      smooth(incomePts),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(colors: [Color(0xFFB9B9FF), Color(0xFF6E6BF5)])
            .createShader(Rect.fromLTWH(0, 0, size.width, chartH)),
    );

    // last active dot
    final lastIdx = data.lastIndexWhere((d) => d.income > 0);
    if (lastIdx >= 0) {
      final p = incomePts[lastIdx];
      canvas.drawCircle(p, 6, Paint()..color = C.accent.withValues(alpha: 0.18));
      canvas.drawCircle(p, 3, Paint()..color = Colors.white);
    }

    // x labels
    final labels = [0, (data.length / 3).round(), (data.length * 2 / 3).round(), data.length - 1];
    for (final i in labels) {
      if (i < 0 || i >= data.length) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: fa(data[i].day.toString()),
          style: T.cap.copyWith(fontSize: 8.5, color: C.ink3),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      final dx = (size.width / math.max(1, data.length - 1)) * i;
      final x = (dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(x, chartH + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) => old.data != data;
}
