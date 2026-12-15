import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import '../notifications.dart';
import '../ringtone.dart';
import 'appointment_form_page.dart';
import 'glass.dart';
import 'icons.dart';
import 'nav.dart';
import 'skeleton.dart';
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
                      padding: Layout.page(context),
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
                                      style: T.cap.copyWith(fontSize: 11.5),
                                    ),
                                  ],
                                ),
                              ),
                              const IconBadge(
                                  icon: Hi.notificationActive,
                                  color: C.amber,
                                  size: 36),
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
                                icon: Hi.shield,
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
                                icon: Hi.playCircle,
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
                        const SectionTitle(title: 'صدای آلارم'),
                        GlassPanel(
                          radius: 20,
                          blur: 18,
                          tint: 0.05,
                          borderOpacity: 0.14,
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                          onTap: DeviceRingtones.supported
                              ? () => _pickRingtone(context)
                              : null,
                          child: Row(
                            children: [
                              const IconBadge(icon: Hi.sound, color: C.violet, size: 38),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      store.ringtoneTitle.isEmpty
                                          ? 'آلارم پیش‌فرض گوشی'
                                          : store.ringtoneTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: T.h3.copyWith(fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      DeviceRingtones.supported
                                          ? 'برای تغییر، از رینگتون‌های خود گوشی انتخاب کنید'
                                          : 'در iOS صدای اعلان سیستمی پخش می‌شود',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: T.cap.copyWith(fontSize: 11.5),
                                    ),
                                  ],
                                ),
                              ),
                              if (DeviceRingtones.supported) ...[
                                const SizedBox(width: 6),
                                const AppIcon(Hi.chevronForward, size: 17, color: C.ink3),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        SectionTitle(
                          title: 'نوبت‌های زمان‌بندی‌شده',
                          action: '${fa(upcoming.length.toString())} مورد',
                        ),
                        if (upcoming.isEmpty)
                          EmptyState(
                            icon: Hi.alarmOff,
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
                                                style: T.h3.copyWith(fontSize: 13.5)),
                                            Text(
                                              '${jDate(a.dateTime)} • ${clock(a.start)} • ${a.serviceName}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: T.cap.copyWith(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => _editAlarmSheet(context, a),
                                        child: StatusPill(
                                          icon: Hi.edit,
                                          label: a.reminder
                                              ? '${fa(a.reminderMin.toString())} دقیقه'
                                              : 'خاموش',
                                          color: a.reminder ? C.mint : C.ink3,
                                        ),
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
                              const AppIcon(Hi.info, size: 15, color: C.ink3),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'یادآوری‌ها کاملاً آفلاین روی گوشی زمان‌بندی می‌شوند و صدای آلارم از رینگتون‌های خود گوشی پخش می‌شود. برای ارسال دقیق، دسترسی «اعلان» و «آلارم دقیق» را در تنظیمات اندروید فعال کنید.',
                                  style: T.cap.copyWith(fontSize: 11.5, height: 1.9),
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

  Future<void> _pickRingtone(BuildContext context) async {
    final store = AppStore.i;
    await showGlassSheet<void>(
      context: context,
      builder: (ctx) => _RingtoneSheet(store: store),
    );
  }

  Future<void> _editAlarmSheet(BuildContext context, Appt a) async {
    final store = AppStore.i;
    await showGlassSheet<void>(
      context: context,
      builder: (ctx) => _AlarmEditSheet(
        store: store,
        appt: a,
        onEditFull: () {
          Navigator.pop(ctx);
          Navigator.of(context).push(glassRoute(AppointmentFormPage(appointment: a)));
        },
      ),
    );
  }
}

/// Quick editor for a single appointment alarm: on/off + reminder time.
class _AlarmEditSheet extends StatefulWidget {
  const _AlarmEditSheet({
    required this.store,
    required this.appt,
    required this.onEditFull,
  });

  final AppStore store;
  final Appt appt;
  final VoidCallback onEditFull;

  @override
  State<_AlarmEditSheet> createState() => _AlarmEditSheetState();
}

class _AlarmEditSheetState extends State<_AlarmEditSheet> {
  static const _options = [10, 30, 60, 120, 180];

  late bool _enabled = widget.appt.reminder;
  late int _minutes = widget.appt.reminderMin;

  void _save() {
    final a = widget.appt
      ..reminder = _enabled
      ..reminderMin = _minutes;
    widget.store.updateAppt(a);
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.pop(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(SnackBar(
      content: Text(
        _enabled
            ? 'آلارم ${a.customerName} روی ${fa(_minutes.toString())} دقیقه قبل تنظیم شد'
            : 'آلارم ${a.customerName} خاموش شد',
        style: T.body.copyWith(fontSize: 13.5),
      ),
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.appt;
    final options = (<int>{..._options, _minutes}.toList()..sort());
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('ویرایش آلارم', style: T.h2, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(
          '${a.customerName} • ${jDate(a.dateTime)} • ${clock(a.start)}',
          style: T.cap,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 14),
        GlassPanel(
          radius: 18,
          blur: 14,
          tint: 0.05,
          borderOpacity: 0.14,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Switch.adaptive(
                value: _enabled,
                activeTrackColor: C.accent.withValues(alpha: 0.6),
                activeThumbColor: Colors.white,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('یادآوری این نوبت', style: T.h3.copyWith(fontSize: 14)),
                    Text(
                      _enabled
                          ? '${fa(_minutes.toString())} دقیقه قبل از شروع نوبت'
                          : 'آلارم خاموش است',
                      style: T.cap.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_enabled) ...[
          const SizedBox(height: 12),
          Text('چه زمانی آلارم زده شود؟', style: T.cap.copyWith(fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: options
                .map((m) => GlassChip(
                      label: '${fa(m.toString())} دقیقه قبل',
                      selected: _minutes == m,
                      onTap: () => setState(() => _minutes = m),
                    ))
                .toList(),
          ),
        ],
        const SizedBox(height: 16),
        GlassButton(
          label: 'ذخیره آلارم',
          icon: Hi.tick,
          height: 48,
          onPressed: _save,
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: widget.onEditFull,
          child: Text('ویرایش کامل نوبت',
              style: T.body2.copyWith(fontSize: 13, color: C.accent)),
        ),
      ],
    );
  }
}

/// Bottom sheet listing the device's own ringtones with a short preview.
class _RingtoneSheet extends StatefulWidget {
  const _RingtoneSheet({required this.store});
  final AppStore store;

  @override
  State<_RingtoneSheet> createState() => _RingtoneSheetState();
}

class _RingtoneSheetState extends State<_RingtoneSheet> {
  List<RingtoneOption>? _items;
  String? _playing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DeviceRingtones.list();
    if (!mounted) return;
    setState(() => _items = list);
  }

  @override
  void dispose() {
    DeviceRingtones.stop();
    super.dispose();
  }

  Future<void> _preview(RingtoneOption o) async {
    if (_playing == o.uri) {
      await DeviceRingtones.stop();
      if (mounted) setState(() => _playing = null);
      return;
    }
    setState(() => _playing = o.uri);
    await DeviceRingtones.preview(o.uri, seconds: 4);
    await Future<void>.delayed(const Duration(seconds: 4));
    if (mounted && _playing == o.uri) setState(() => _playing = null);
  }

  Future<void> _select(RingtoneOption? o) async {
    await DeviceRingtones.stop();
    await widget.store.setRingtone(o?.uri ?? '', o?.title ?? '');
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.pop(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(SnackBar(
      content: Text(
        o == null
            ? 'صدای آلارم روی پیش‌فرض گوشی تنظیم شد'
            : 'صدای آلارم: ${o.title}',
        style: T.body.copyWith(fontSize: 13.5),
      ),
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.store.ringtoneUri;
    final maxH = MediaQuery.of(context).size.height * 0.55;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('صدای آلارم', style: T.h2),
        const SizedBox(height: 4),
        Text('یکی از رینگتون‌های گوشی را انتخاب کنید', style: T.cap),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: _items == null
              ? const SkeletonRows(count: 3, height: 54)
              : ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    _row(
                      title: 'آلارم پیش‌فرض گوشی',
                      type: 'پیش‌فرض سیستم',
                      uri: '',
                      selected: current.isEmpty,
                      previewUri: _items!.isNotEmpty ? _items!.first.uri : null,
                      onSelect: () => _select(null),
                    ),
                    ..._items!.map((o) => _row(
                          title: o.title,
                          type: o.typeLabel,
                          uri: o.uri,
                          selected: current == o.uri,
                          previewUri: o.uri,
                          onSelect: () => _select(o),
                        )),
                  ],
                ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _row({
    required String title,
    required String type,
    required String uri,
    required bool selected,
    required String? previewUri,
    required VoidCallback onSelect,
  }) {
    final playing = _playing != null && _playing == (uri.isEmpty ? previewUri : uri);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassPanel(
        radius: 16,
        blur: 12,
        tint: selected ? 0.10 : 0.04,
        borderOpacity: selected ? 0.32 : 0.10,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: onSelect,
        child: Row(
          children: [
            if (previewUri != null)
              GlassIconButton(
                icon: playing ? Hi.close : Hi.playCircle,
                size: 34,
                color: playing ? C.rose : C.accent,
                onTap: () => _preview(RingtoneOption(title: title, uri: previewUri, type: 'alarm')),
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.body.copyWith(
                          fontSize: 13.5,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(type, style: T.cap.copyWith(fontSize: 11.5)),
                ],
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 8),
              const AppIcon(Hi.checkCircle, color: C.accent, size: 19),
            ],
          ],
        ),
      ),
    );
  }
}
