import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'appointment_form_page.dart';
import 'glass.dart';
import 'nav.dart';
import 'widgets.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  int _mode = 0;
  late DateTime _selected = widget.initialDate ?? DateTime.now();

  void _shiftWeek(int delta) => setState(() {
        _selected = _selected.add(Duration(days: delta * 7));
      });

  void _shiftMonth(int delta) {
    final j = toJ(_selected);
    var m = j.month + delta;
    var y = j.year;
    if (m < 1) {
      m = 12;
      y -= 1;
    } else if (m > 12) {
      m = 1;
      y += 1;
    }
    final len = jMonthLength(y, m);
    final day = j.day > len ? len : j.day;
    setState(() => _selected = jToDateTime(y, m, day));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Column(
          children: [
            ScreenHeader(
              title: 'نوبت‌ها',
              subtitle: 'تقویم و برنامه سالن',
              trailingIcon: Icons.today_rounded,
              onTrailing: () => setState(() => _selected = DateTime.now()),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                physics: const BouncingScrollPhysics(),
                children: [
                  GlassSegmented(
                    items: const ['روزانه', 'هفتگی', 'ماهانه'],
                    index: _mode,
                    onChanged: (i) => setState(() => _mode = i),
                  ),
                  const SizedBox(height: 12),
                  if (_mode == 2)
                    _MonthCalendar(
                      month: _selected,
                      onSelect: (d) => setState(() => _selected = d),
                      onShift: _shiftMonth,
                    )
                  else
                    _WeekStrip(
                      selected: _selected,
                      onSelect: (d) => setState(() => _selected = d),
                      onShift: _shiftWeek,
                      rangeLabel: _mode == 1 ? '${jDate(startOfWeek(_selected))} تا ${jDate(startOfWeek(_selected).add(const Duration(days: 6)))}' : null,
                    ),
                  const SizedBox(height: 16),
                  if (_mode == 1)
                    _WeekGrid(
                      day: _selected,
                      onOpen: (a) => _openAppt(context, a),
                    )
                  else ...[
                    SectionTitle(
                      title: jDateFull(_selected),
                      action: '${fa(store.apptsOn(_selected).length.toString())} نوبت',
                    ),
                    ..._dayList(context, store),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _dayList(BuildContext context, AppStore store) {
    final list = store.apptsOn(_selected);
    if (list.isEmpty) {
      return [
        EmptyState(
          icon: Icons.event_note_rounded,
          title: 'برای این روز نوبتی ثبت نشده',
          subtitle: 'نوبت جدید ثبت کنید؛ تداخل با نوبت‌های دیگر به‌صورت خودکار بررسی می‌شود.',
          action: 'ثبت نوبت جدید',
          onAction: () => Navigator.of(context).push(
            glassRoute(AppointmentFormPage(initialDate: _selected)),
          ),
        ),
      ];
    }
    final active = list.where((a) => a.status.isActive).toList();
    final others = list.where((a) => !a.status.isActive).toList();

    return [
      ...active.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: ApptCard(appt: a, onTap: () => _openAppt(context, a)),
          )),
      const SizedBox(height: 4),
      GlassButton(
        label: 'ثبت نوبت',
        primary: false,
        height: 48,
        icon: Icons.add_rounded,
        onPressed: () => Navigator.of(context).push(
          glassRoute(AppointmentFormPage(initialDate: _selected)),
        ),
      ),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 18),
        SectionTitle(
          title: 'پایان‌یافته و لغوشده',
          action: '${fa(others.length.toString())} مورد',
        ),
        ...others.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Opacity(
                opacity: 0.72,
                child: ApptCard(appt: a, onTap: () => _openAppt(context, a)),
              ),
            )),
      ],
    ];
  }

  void _openAppt(BuildContext context, Appt a) {
    Navigator.of(context).push(glassRoute(AppointmentFormPage(appointment: a)));
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selected,
    required this.onSelect,
    required this.onShift,
    this.rangeLabel,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onShift;
  final String? rangeLabel;

  @override
  Widget build(BuildContext context) {
    final start = startOfWeek(selected);
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    final store = AppStore.i;

    return GlassPanel(
      radius: 24,
      blur: 22,
      tint: 0.05,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: Column(
        children: [
          Row(
            children: [
              GlassIconButton(
                icon: Icons.chevron_right_rounded,
                size: 30,
                onTap: () => onShift(-1),
              ),
              Expanded(
                child: Text(
                  rangeLabel ?? jMonthTitle(selected),
                  textAlign: TextAlign.center,
                  style: T.body.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              GlassIconButton(
                icon: Icons.chevron_left_rounded,
                size: 30,
                onTap: () => onShift(1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: days.map((d) {
              final isSel = sameDay(d, selected);
              final isToday = sameDay(d, DateTime.now());
              final count = store.apptsOn(d).length;
              final idx = (d.weekday + 1) % 7;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isSel
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF5B58C8), Color(0xFF423CA8)])
                          : null,
                      color: isSel ? null : Colors.white.withValues(alpha: isToday ? 0.07 : 0.025),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: isSel ? 0.25 : 0.07),
                        width: 1,
                      ),
                      boxShadow: isSel
                          ? [
                              BoxShadow(
                                color: C.accentDeep.withValues(alpha: 0.55),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(jWeekDaysShort[idx],
                            style: T.cap.copyWith(
                                fontSize: 9.5,
                                color: isSel ? Colors.white70 : C.ink3)),
                        const SizedBox(height: 3),
                        Text(fa(toJ(d).day.toString()),
                            style: T.body.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: isSel ? Colors.white : C.ink)),
                        const SizedBox(height: 3),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: count == 0
                                ? Colors.transparent
                                : (isSel ? Colors.white : C.accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.onSelect,
    required this.onShift,
  });

  final DateTime month;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final j = toJ(month);
    final startIdx = jMonthStartIndex(j.year, j.month);
    final len = jMonthLength(j.year, j.month);
    final cells = <int?>[
      ...List<int?>.filled(startIdx, null),
      ...List.generate(len, (i) => i + 1),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final store = AppStore.i;

    return GlassPanel(
      radius: 24,
      blur: 22,
      tint: 0.05,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              GlassIconButton(
                  icon: Icons.chevron_right_rounded, size: 30, onTap: () => onShift(-1)),
              Expanded(
                child: Text(jMonthTitle(month),
                    textAlign: TextAlign.center,
                    style: T.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
              GlassIconButton(
                  icon: Icons.chevron_left_rounded, size: 30, onTap: () => onShift(1)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: jWeekDaysShort
                .map((d) => Expanded(
                      child: Center(child: Text(d, style: T.cap.copyWith(fontSize: 9.5))),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          ...List.generate(cells.length ~/ 7, (row) {
            return Row(
              children: List.generate(7, (col) {
                final day = cells[row * 7 + col];
                if (day == null) return const Expanded(child: SizedBox(height: 42));
                final dt = jToDateTime(j.year, j.month, day);
                final isSel = sameDay(dt, month);
                final isToday = sameDay(dt, DateTime.now());
                final has = store.apptsOn(dt).isNotEmpty;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelect(dt),
                    child: Container(
                      height: 42,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSel ? C.accent.withValues(alpha: 0.24) : null,
                        border: Border.all(
                          color: isSel
                              ? C.accent.withValues(alpha: 0.55)
                              : (isToday ? Colors.white.withValues(alpha: 0.16) : Colors.transparent),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(fa(day.toString()),
                              style: T.body.copyWith(
                                  fontSize: 12,
                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w400,
                                  color: isSel ? Colors.white : C.ink)),
                          const SizedBox(height: 2),
                          Container(
                            width: 3.5,
                            height: 3.5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: has ? (isSel ? Colors.white : C.accent) : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.day, required this.onOpen});

  final DateTime day;
  final ValueChanged<Appt> onOpen;

  static const _hourH = 44.0;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    final start = startOfWeek(day);
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    final openMin = store.salon?.workStart ?? 9 * 60;
    final closeMin = store.salon?.workEnd ?? 21 * 60;
    final hours = List.generate(((closeMin - openMin) / 60).ceil(), (i) => openMin + i * 60);
    final totalH = hours.length * _hourH;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassPanel(
          radius: 24,
          blur: 22,
          tint: 0.05,
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 34),
                  ...days.map((d) {
                    final idx = (d.weekday + 1) % 7;
                    final isSel = sameDay(d, day);
                    return Expanded(
                      child: Column(
                        children: [
                          Text(jWeekDaysShort[idx],
                              style: T.cap.copyWith(fontSize: 9.5, color: isSel ? C.accent : C.ink3)),
                          const SizedBox(height: 2),
                          Text(fa(toJ(d).day.toString()),
                              style: T.body.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                  color: isSel ? C.ink : C.ink2)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: totalH,
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Column(
                        children: hours
                            .map((h) => SizedBox(
                                  height: _hourH,
                                  child: Align(
                                    alignment: Alignment.topRight,
                                    child: Transform.translate(
                                      offset: const Offset(0, -5),
                                      child: Text(clock(h),
                                          style: T.cap.copyWith(fontSize: 8.5)),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(builder: (context, c) {
                        final colW = c.maxWidth / 7;
                        return Stack(
                          children: [
                            // grid cells
                            Row(
                              children: days.map((d) {
                                final isSel = sameDay(d, day);
                                return SizedBox(
                                  width: colW,
                                  child: Column(
                                    children: hours
                                        .map((h) => Container(
                                              height: _hourH,
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  top: BorderSide(
                                                      color: Colors.white.withValues(alpha: 0.045)),
                                                  right: BorderSide(
                                                      color: Colors.white.withValues(alpha: 0.03)),
                                                ),
                                                color: isSel
                                                    ? Colors.white.withValues(alpha: 0.022)
                                                    : null,
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                );
                              }).toList(),
                            ),
                            // appointments
                            ...days.asMap().entries.expand((entry) {
                              final col = entry.key;
                              final d = entry.value;
                              final list = store.apptsOn(d);
                              return list.map((a) {
                                final top = ((a.start - openMin) / 60) * _hourH;
                                final height = ((a.duration / 60) * _hourH).clamp(20.0, totalH);
                                if (top < 0 || top > totalH) return const SizedBox.shrink();
                                return Positioned(
                                  top: top,
                                  right: c.maxWidth - (col + 1) * colW + 2,
                                  width: colW - 4,
                                  height: height,
                                  child: GestureDetector(
                                    onTap: () => onOpen(a),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(7),
                                        gradient: LinearGradient(
                                          begin: Alignment.topRight,
                                          end: Alignment.bottomLeft,
                                          colors: [
                                            a.status.color.withValues(alpha: 0.55),
                                            a.status.color.withValues(alpha: 0.28),
                                          ],
                                        ),
                                        border: Border.all(
                                            color: a.status.color.withValues(alpha: 0.6),
                                            width: 0.8),
                                        boxShadow: [
                                          BoxShadow(
                                              color: a.status.color.withValues(alpha: 0.25),
                                              blurRadius: 8),
                                        ],
                                      ),
                                      child: Text(
                                        a.customerName,
                                        maxLines: height > 34 ? 2 : 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.cap.copyWith(
                                            fontSize: 8, color: Colors.white, height: 1.4),
                                      ),
                                    ),
                                  ),
                                );
                              });
                            }),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _legendDot(C.mint, 'انجام شده'),
                  const SizedBox(width: 10),
                  _legendDot(C.accent, 'در انتظار'),
                  const SizedBox(width: 10),
                  _legendDot(C.violet, 'رزرو شده'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassButton(
          label: 'ثبت نوبت برای ${jDate(day)}',
          primary: false,
          height: 48,
          icon: Icons.add_rounded,
          onPressed: () => Navigator.of(context)
              .push(glassRoute(AppointmentFormPage(initialDate: day))),
        ),
      ],
    );
  }

  Widget _legendDot(Color c, String label) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c,
              boxShadow: [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 6)]),
        ),
        const SizedBox(width: 4),
        Text(label, style: T.cap.copyWith(fontSize: 9)),
      ],
    );
  }
}
