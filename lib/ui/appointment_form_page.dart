import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'customer_form_page.dart';
import 'glass.dart';
import 'icons.dart';
import 'nav.dart';
import 'pickers.dart';

class AppointmentFormPage extends StatefulWidget {
  const AppointmentFormPage({super.key, this.appointment, this.initialDate});

  final Appt? appointment;
  final DateTime? initialDate;

  @override
  State<AppointmentFormPage> createState() => _AppointmentFormPageState();
}

class _AppointmentFormPageState extends State<AppointmentFormPage> {
  Customer? _customer;
  Service? _service;
  late DateTime _date;
  late int _start;
  late int _duration;
  late int _price;
  late bool _reminder;
  late int _reminderMin;
  late ApptStatus _status;

  static const _reminderOptions = [10, 30, 60, 120, 180];

  final _note = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String? _error;

  bool get _isEdit => widget.appointment != null;

  @override
  void initState() {
    super.initState();
    final a = widget.appointment;
    final store = AppStore.i;
    _date = a != null ? parseDayKey(a.day) : (widget.initialDate ?? DateTime.now());
    _start = a?.start ?? (store.salon?.workStart ?? 9 * 60) + 60;
    _duration = a?.duration ?? 60;
    _price = a?.price ?? 0;
    _reminder = a?.reminder ?? true;
    _reminderMin = a?.reminderMin ?? store.defaultReminder;
    _status = a?.status ?? ApptStatus.reserved;
    _note.text = a?.note ?? '';
    _durationCtrl.text = _duration.toString();
    _priceCtrl.text = _price == 0 ? '' : _price.toString();
    if (a != null) {
      _customer = store.customerById(a.customerId);
      _service = store.serviceById(a.serviceId);
    }
  }

  @override
  void dispose() {
    _note.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomer() async {
    final store = AppStore.i;
    if (store.customers.isEmpty) {
      final c = await Navigator.of(context).push<Customer>(glassRoute(const CustomerFormPage()));
      if (c != null) setState(() => _customer = c);
      return;
    }
    final res = await showGlassSheet<Object>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GlassChip(
                label: 'مشتری جدید +',
                selected: true,
                onTap: () => Navigator.pop(ctx, 'new'),
              ),
              const Spacer(),
              Text('انتخاب مشتری', style: T.h2),
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.5),
            child: SingleChildScrollView(
              child: Column(
                children: store.customers.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassPanel(
                      radius: 16,
                      blur: 12,
                      tint: 0.04,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      onTap: () => Navigator.pop(ctx, c),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(c.name, style: T.h3.copyWith(fontSize: 13.5)),
                              Text(c.phone.isEmpty ? 'بدون شماره' : fa(c.phone),
                                  style: T.cap.copyWith(fontSize: 11.5)),
                            ],
                          ),
                          const Spacer(),
                          AppIcon(Hi.user, size: 18, color: C.ink3),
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
    if (!mounted || res == null) return;
    if (res == 'new') {
      final c = await Navigator.of(context).push<Customer>(glassRoute(const CustomerFormPage()));
      if (c != null) setState(() => _customer = c);
    } else if (res is Customer) {
      setState(() => _customer = res);
    }
  }

  Future<void> _pickService() async {
    final store = AppStore.i;
    if (store.services.isEmpty) {
      toast(context, 'اول یک خدمت در بخش مدیریت تعریف کنید', error: true);
      return;
    }
    final s = await pickOptionSheet<Service>(
      context,
      title: 'انتخاب خدمت',
      selected: _service,
      options: store.services
          .where((e) => e.active)
          .map((e) => (
                label: e.name,
                value: e,
                hint: '${money(e.price)} تومان • ${durLabel(e.duration)}',
              ))
          .toList(),
    );
    if (s != null) {
      setState(() {
        _service = s;
        _duration = s.duration;
        _price = s.price;
        _durationCtrl.text = _duration.toString();
        _priceCtrl.text = _price.toString();
      });
    }
  }

  Future<void> _save() async {
    if (_customer == null) {
      setState(() => _error = 'مشتری را انتخاب کنید');
      return;
    }
    if (_service == null) {
      setState(() => _error = 'نوع خدمت را انتخاب کنید');
      return;
    }
    if (_duration <= 0) {
      setState(() => _error = 'مدت خدمت را وارد کنید');
      return;
    }
    final store = AppStore.i;
    final key = dayKey(_date);
    final excludeId = widget.appointment?.id;
    final conflicts = store.conflictsFor(key, _start, _duration, excludeId: excludeId);
    if (conflicts.isNotEmpty) {
      final newStart = await Navigator.of(context).push<int>(
        glassRoute(ConflictPage(
          date: _date,
          start: _start,
          duration: _duration,
          conflicts: conflicts,
          excludeId: excludeId,
        )),
      );
      if (newStart == null) return;
      setState(() => _start = newStart);
    }
    await _persist();
  }

  Future<void> _persist() async {
    final store = AppStore.i;
    if (_isEdit) {
      final a = widget.appointment!
        ..customerId = _customer!.id
        ..customerName = _customer!.name
        ..serviceId = _service!.id
        ..serviceName = _service!.name
        ..day = dayKey(_date)
        ..start = _start
        ..duration = _duration
        ..price = _price
        ..note = _note.text.trim()
        ..status = _status
        ..reminder = _reminder
        ..reminderMin = _reminderMin;
      store.updateAppt(a);
      if (!mounted) return;
      toast(context, 'تغییرات ذخیره شد');
      Navigator.pop(context);
    } else {
      final a = Appt(
        id: newId(),
        customerId: _customer!.id,
        customerName: _customer!.name,
        serviceId: _service!.id,
        serviceName: _service!.name,
        day: dayKey(_date),
        start: _start,
        duration: _duration,
        price: _price,
        note: _note.text.trim(),
        status: _status,
        reminder: _reminder,
        reminderMin: _reminderMin,
        createdAt: DateTime.now(),
      );
      store.addAppt(a);
      if (!mounted) return;
      toast(context, 'نوبت ${_customer!.name} برای ${jDate(_date)} ساعت ${clock(_start)} ثبت شد');
      Navigator.pop(context);
    }
  }

  Future<void> _delete() async {
    final ok = await confirmSheet(
      context,
      title: 'حذف نوبت',
      message:
          'نوبت ${widget.appointment!.customerName} از تقویم حذف می‌شود و یادآوری آن لغو خواهد شد. این کار قابل بازگشت نیست.',
      confirmLabel: 'حذف قطعی',
      danger: true,
    );
    if (!ok) return;
    AppStore.i.deleteAppt(widget.appointment!.id);
    if (!mounted) return;
    toast(context, 'نوبت حذف شد');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: _isEdit ? 'ویرایش نوبت' : 'ثبت نوبت',
                subtitle: _isEdit
                    ? 'پروفایل نوبت ${widget.appointment!.customerName}'
                    : 'تنظیم زمان و جزئیات خدمت',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: Layout.page(context, top: 4, bottom: 40),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    SectionTitle(title: 'مشتری و خدمت'),
                    GlassSelect(
                      label: 'مشتری',
                      value: _customer == null
                          ? null
                          : '${_customer!.name}${_customer!.phone.isEmpty ? '' : ' • ${fa(_customer!.phone)}'}',
                      icon: Hi.user,
                      onTap: _pickCustomer,
                    ),
                    const SizedBox(height: 10),
                    GlassSelect(
                      label: 'نوع خدمت',
                      value: _service?.name,
                      icon: Hi.scissors,
                      onTap: _pickService,
                    ),
                    const SizedBox(height: 18),
                    SectionTitle(title: 'زمان و مبلغ'),
                    Row(
                      children: [
                        Expanded(
                          child: GlassSelect(
                            label: 'تاریخ شمسی',
                            value: '${jDate(_date)} ${fa(toJ(_date).year.toString())}',
                            icon: Hi.calendarToday,
                            onTap: () async {
                              final d = await pickJalaliDate(context, initial: _date);
                              if (d != null) setState(() => _date = d);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassSelect(
                            label: 'ساعت شروع',
                            value: clock(_start),
                            icon: Hi.clock,
                            onTap: () async {
                              final t = await pickTimeSheet(context, initial: _start);
                              if (t != null) setState(() => _start = t);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GlassField(
                            label: 'مدت خدمت (دقیقه)',
                            hint: '۶۰',
                            controller: _durationCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.left,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (v) => setState(() => _duration = int.tryParse(v) ?? 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassField(
                            label: 'مبلغ (تومان)',
                            hint: '۰',
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.left,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (v) => setState(() => _price = int.tryParse(v) ?? 0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'توضیحات',
                      hint: 'درخواست مشتری یا جزئیات خدمت را بنویسید…',
                      controller: _note,
                      maxLines: 3,
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 18),
                      SectionTitle(title: 'وضعیت نوبت'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.end,
                        children: ApptStatus.values.map((s) {
                          return GlassChip(
                            label: s.label,
                            color: s.color,
                            selected: _status == s,
                            onTap: () => setState(() => _status = s),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 14),
                    GlassPanel(
                      radius: 18,
                      blur: 16,
                      tint: 0.05,
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Switch.adaptive(
                                value: _reminder,
                                activeTrackColor: C.accent.withValues(alpha: 0.6),
                                activeThumbColor: Colors.white,
                                onChanged: (v) => setState(() => _reminder = v),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('یادآوری آلارم', style: T.h3.copyWith(fontSize: 14)),
                                    Text(
                                      _reminder
                                          ? 'اعلان گوشی ${fa(_reminderMin.toString())} دقیقه پیش از نوبت'
                                          : 'آلارم این نوبت خاموش است',
                                      style: T.cap.copyWith(fontSize: 11.5),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_reminder) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.end,
                                children: (<int>{..._reminderOptions, _reminderMin}.toList()
                                      ..sort())
                                    .map((m) => GlassChip(
                                          label: '${fa(m.toString())} دقیقه قبل',
                                          dense: true,
                                          selected: _reminderMin == m,
                                          onTap: () => setState(() => _reminderMin = m),
                                        ))
                                    .toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: T.cap.copyWith(color: C.rose, fontSize: 12)),
                    ],
                    const SizedBox(height: 18),
                    GlassButton(
                      label: _isEdit ? 'ذخیره تغییرات' : 'بررسی و ثبت نوبت',
                      icon: Hi.tick,
                      onPressed: _save,
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 10),
                      GlassButton(
                        label: 'حذف نوبت',
                        primary: false,
                        color: C.rose,
                        onPressed: _delete,
                      ),
                    ],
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

class ConflictPage extends StatefulWidget {
  const ConflictPage({
    super.key,
    required this.date,
    required this.start,
    required this.duration,
    required this.conflicts,
    this.excludeId,
  });

  final DateTime date;
  final int start;
  final int duration;
  final List<Appt> conflicts;
  final String? excludeId;

  @override
  State<ConflictPage> createState() => _ConflictPageState();
}

class _ConflictPageState extends State<ConflictPage> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    final slots = store
        .freeSlots(dayKey(widget.date), widget.duration, excludeId: widget.excludeId)
        .where((s) => (s - widget.start).abs() <= 240)
        .take(6)
        .toList();
    final c = widget.conflicts.first;

    return Scaffold(
      body: LiquidBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: 'بررسی تداخل',
                subtitle: 'زمان دیگری برای این نوبت انتخاب کنید',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: Layout.page(context, top: 4),
                  children: [
                    GlassPanel(
                      radius: 22,
                      blur: 22,
                      tint: 0.06,
                      borderOpacity: 0.22,
                      gradient: LinearGradient(colors: [
                        C.rose.withValues(alpha: 0.20),
                        C.rose.withValues(alpha: 0.05),
                      ]),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: C.rose.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(color: C.rose.withValues(alpha: 0.35)),
                                ),
                                child: Text('تداخل زمانی',
                                    style: T.cap.copyWith(
                                        fontSize: 10.5, color: C.rose, fontWeight: FontWeight.w600)),
                              ),
                              const Spacer(),
                              Text('نوبت ثبت نشد', style: T.h3),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'بازه ${clock(widget.start)} تا ${clock(widget.start + widget.duration)} با نوبت ${c.customerName} '
                            '(${clock(c.start)} تا ${clock(c.end)}) تداخل دارد.',
                            style: T.body2.copyWith(fontSize: 12.5, height: 1.9),
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SectionTitle(title: 'زمان‌های آزاد پیشنهادی'),
                    if (slots.isEmpty)
                      EmptyState(
                        icon: Hi.calendarRemove,
                        title: 'زمان آزادی در این بازه نیست',
                        subtitle: 'تاریخ دیگری را انتخاب کنید یا مدت خدمت را کاهش دهید.',
                      )
                    else
                      ...slots.map((s) {
                        final sel = _picked == s;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: GlassPanel(
                            radius: 18,
                            blur: 16,
                            tint: sel ? 0.10 : 0.045,
                            borderOpacity: sel ? 0.34 : 0.11,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            onTap: () => setState(() => _picked = s),
                            child: Row(
                              children: [
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: (sel ? C.accent : C.ink3).withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(sel ? 'انتخاب شده' : 'آزاد',
                                      style: T.cap.copyWith(
                                          fontSize: 10.5,
                                          color: sel ? C.accent : C.ink2)),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('${clock(s)} تا ${clock(s + widget.duration)}',
                                        style: T.body.copyWith(
                                            fontSize: 13.5, fontWeight: FontWeight.w600)),
                                    Text(jDateFull(widget.date),
                                        style: T.cap.copyWith(fontSize: 11)),
                                  ],
                                ),
                                const Spacer(),
                                AppIcon(Hi.clock,
                                    size: 17, color: sel ? C.accent : C.ink3),
                              ],
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    GlassButton(
                      label: _picked == null
                          ? 'یک زمان آزاد انتخاب کنید'
                          : 'ثبت برای ساعت ${clock(_picked!)}',
                      icon: Hi.tick,
                      onPressed: _picked == null ? null : () => Navigator.pop(context, _picked),
                    ),
                    const SizedBox(height: 10),
                    GlassButton(
                      label: 'بازگشت به فرم',
                      primary: false,
                      onPressed: () => Navigator.pop(context),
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
