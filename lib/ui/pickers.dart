import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../jalali_utils.dart';
import 'glass.dart';

/// ---- Time picker --------------------------------------------------------
Future<int?> pickTimeSheet(
  BuildContext context, {
  int initial = 540,
  String title = 'انتخاب ساعت',
  int minuteStep = 5,
}) {
  return showGlassSheet<int>(
    context: context,
    builder: (ctx) => _TimeSheet(initial: initial, title: title, minuteStep: minuteStep),
  );
}

class _TimeSheet extends StatefulWidget {
  const _TimeSheet({required this.initial, required this.title, required this.minuteStep});

  final int initial;
  final String title;
  final int minuteStep;

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late int _hour;
  late int _minuteIdx;
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minCtrl;

  int get _minuteCount => 60 ~/ widget.minuteStep;

  @override
  void initState() {
    super.initState();
    _hour = (widget.initial ~/ 60).clamp(0, 23);
    var m = (widget.initial % 60) ~/ widget.minuteStep * widget.minuteStep;
    if (m >= 60) m = 0;
    _minuteIdx = m ~/ widget.minuteStep;
    _hourCtrl = FixedExtentScrollController(initialItem: _hour);
    _minCtrl = FixedExtentScrollController(initialItem: _minuteIdx);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: T.h2),
        const SizedBox(height: 14),
        SizedBox(
          height: 168,
          child: Row(
            children: [
              Expanded(
                child: _Wheel(
                  controller: _hourCtrl,
                  count: 24,
                  label: (i) => fa(i.toString().padLeft(2, '0')),
                  onChanged: (i) => _hour = i,
                ),
              ),
              Text(':', style: T.h1.copyWith(color: C.ink3)),
              Expanded(
                child: _Wheel(
                  controller: _minCtrl,
                  count: _minuteCount,
                  label: (i) => fa((i * widget.minuteStep).toString().padLeft(2, '0')),
                  onChanged: (i) => _minuteIdx = i,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassButton(
          label: 'تایید ساعت',
          onPressed: () => Navigator.pop(
            context,
            _hour * 60 + _minuteIdx * widget.minuteStep,
          ),
        ),
      ],
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.controller,
    required this.count,
    required this.label,
    required this.onChanged,
  });

  final FixedExtentScrollController controller;
  final int count;
  final String Function(int) label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      itemExtent: 44,
      diameterRatio: 1.6,
      perspective: 0.004,
      physics: const FixedExtentScrollPhysics(),
      controller: controller,
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (_, i) => Center(
          child: Text(label(i), style: T.num.copyWith(fontSize: 20, color: C.ink)),
        ),
      ),
    );
  }
}

/// ---- Jalali date picker -------------------------------------------------
Future<DateTime?> pickJalaliDate(
  BuildContext context, {
  DateTime? initial,
  String title = 'انتخاب تاریخ',
}) {
  var selected = initial ?? DateTime.now();
  var j = toJ(selected);
  var year = j.year;
  var month = j.month;

  return showGlassSheet<DateTime>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setState) {
        final startIdx = jMonthStartIndex(year, month);
        final len = jMonthLength(year, month);
        final cells = <int?>[
          ...List<int?>.filled(startIdx, null),
          ...List.generate(len, (i) => i + 1),
        ];
        while (cells.length % 7 != 0) {
          cells.add(null);
        }

        void shift(int delta) {
          setState(() {
            var m = month + delta;
            var y = year;
            if (m < 1) {
              m = 12;
              y -= 1;
            } else if (m > 12) {
              m = 1;
              y += 1;
            }
            month = m;
            year = y;
          });
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: T.h2),
            const SizedBox(height: 12),
            Row(
              children: [
                GlassIconButton(
                  icon: Icons.chevron_right_rounded,
                  size: 36,
                  onTap: () => shift(-1),
                ),
                Expanded(
                  child: Text(
                    '${jMonths[month - 1]} ${fa(year.toString())}',
                    textAlign: TextAlign.center,
                    style: T.h3,
                  ),
                ),
                GlassIconButton(
                  icon: Icons.chevron_left_rounded,
                  size: 36,
                  onTap: () => shift(1),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: jWeekDaysShort
                  .map((d) => Expanded(
                        child: Center(
                          child: Text(d, style: T.cap.copyWith(fontSize: 10.5)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 6),
            ...List.generate(cells.length ~/ 7, (row) {
              return Row(
                children: List.generate(7, (col) {
                  final day = cells[row * 7 + col];
                  if (day == null) return const Expanded(child: SizedBox(height: 44));
                  final dt = jToDateTime(year, month, day);
                  final isSel = sameDay(dt, selected);
                  final isToday = sameDay(dt, DateTime.now());
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selected = dt),
                      child: Container(
                        height: 44,
                        margin: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: isSel
                              ? C.accent.withValues(alpha: 0.26)
                              : (isToday ? Colors.white.withValues(alpha: 0.06) : null),
                          border: Border.all(
                            color: isSel
                                ? C.accent.withValues(alpha: 0.6)
                                : (isToday
                                    ? Colors.white.withValues(alpha: 0.18)
                                    : Colors.transparent),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            fa(day.toString()),
                            style: T.body.copyWith(
                              fontSize: 13,
                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w400,
                              color: isSel ? Colors.white : C.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
            const SizedBox(height: 14),
            GlassButton(
              label: 'تایید ${jDateFull(selected)}',
              onPressed: () => Navigator.pop(ctx, dateOnly(selected)),
            ),
          ],
        );
      });
    },
  );
}

/// ---- Generic option sheet ----------------------------------------------
Future<V?> pickOptionSheet<V>(
  BuildContext context, {
  required String title,
  required List<({String label, V value, String? hint})> options,
  V? selected,
}) {
  return showGlassSheet<V>(
    context: context,
    builder: (ctx) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: T.h2),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.55),
            child: SingleChildScrollView(
              child: Column(
                children: options.map((o) {
                  final isSel = o.value == selected;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassPanel(
                      radius: 16,
                      blur: 12,
                      tint: isSel ? 0.10 : 0.04,
                      borderOpacity: isSel ? 0.32 : 0.10,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      onTap: () => Navigator.pop(ctx, o.value),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(o.label,
                                    style: T.body.copyWith(
                                        fontSize: 13.5,
                                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)),
                                if (o.hint != null) ...[
                                  const SizedBox(height: 2),
                                  Text(o.hint!, style: T.cap),
                                ],
                              ],
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_circle_rounded, color: C.accent, size: 19),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      );
    },
  );
}

/// ---- Confirm sheet ------------------------------------------------------
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'تایید',
  String cancelLabel = 'انصراف',
  bool danger = false,
}) async {
  final res = await showGlassSheet<bool>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (danger ? C.rose : C.accent).withValues(alpha: 0.16),
            border: Border.all(color: (danger ? C.rose : C.accent).withValues(alpha: 0.3)),
          ),
          child: Icon(danger ? Icons.delete_outline_rounded : Icons.help_outline_rounded,
              color: danger ? C.rose : C.accent),
        ),
        const SizedBox(height: 12),
        Text(title, style: T.h2, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(message, style: T.body2, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        GlassButton(
          label: confirmLabel,
          color: danger ? C.rose : C.accent,
          onPressed: () => Navigator.pop(ctx, true),
        ),
        const SizedBox(height: 8),
        GlassButton(
          label: cancelLabel,
          primary: false,
          onPressed: () => Navigator.pop(ctx, false),
        ),
      ],
    ),
  );
  return res ?? false;
}
