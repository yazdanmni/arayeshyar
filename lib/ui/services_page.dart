import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'nav.dart';
import 'pickers.dart';
import 'widgets.dart';

IconData serviceIcon(String category) => switch (category) {
      'رنگ' => Icons.palette_outlined,
      'کوتاهی' => Icons.content_cut_rounded,
      'ناخن' => Icons.back_hand_outlined,
      'مراقبت' => Icons.spa_outlined,
      'میکاپ' => Icons.auto_awesome_outlined,
      _ => Icons.water_drop_outlined,
    };

Color serviceColor(String category) => switch (category) {
      'رنگ' => C.violet,
      'کوتاهی' => C.accent,
      'ناخن' => C.rose,
      'مراقبت' => C.mint,
      'میکاپ' => C.amber,
      _ => C.blue,
    };

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  String _filter = 'همه';

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final list = _filter == 'همه'
            ? store.services
            : store.services.where((s) => s.category == _filter).toList();
        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'خدمات و تعرفه‌ها',
                    subtitle: 'مدیریت منو و قیمت خدمات',
                    onBack: () => Navigator.pop(context),
                    trailingIcon: Icons.add_rounded,
                    onTrailing: () =>
                        Navigator.of(context).push(glassRoute(const ServiceFormPage())),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        Row(
                          children: [
                            GlassChip(
                              label: 'خدمت جدید +',
                              selected: true,
                              onTap: () => Navigator.of(context)
                                  .push(glassRoute(const ServiceFormPage())),
                            ),
                            const Spacer(),
                            Text('${fa(store.services.length.toString())} خدمت',
                                style: T.h1.copyWith(fontSize: 19)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Row(
                            children: ['همه', ...serviceCategories].map((c) {
                              return Padding(
                                padding: const EdgeInsets.only(left: 7),
                                child: GlassChip(
                                  label: c,
                                  selected: _filter == c,
                                  onTap: () => setState(() => _filter = c),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (list.isEmpty)
                          EmptyState(
                            icon: Icons.design_services_rounded,
                            title: store.services.isEmpty
                                ? 'هنوز خدمتی تعریف نشده'
                                : 'در این دسته خدمتی نیست',
                            subtitle:
                                'خدمات با قیمت و مدت زمان، پایه محاسبه فاکتور و نوبت‌ها هستند.',
                            action: 'تعریف خدمت',
                            onAction: () => Navigator.of(context)
                                .push(glassRoute(const ServiceFormPage())),
                          )
                        else
                          ...list.map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: _ServiceTile(
                                  service: s,
                                  onTap: () => Navigator.of(context).push(
                                    glassRoute(ServiceFormPage(service: s)),
                                  ),
                                ),
                              )),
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

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service, this.onTap});

  final Service service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = serviceColor(service.category);
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon: serviceIcon(service.category), color: color, size: 44),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    StatusPill(label: service.category, color: color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(service.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: T.h3.copyWith(fontSize: 14)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${durLabel(service.duration)}${service.note.isEmpty ? '' : ' • ${service.note}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.cap.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(money(service.price),
                  style: T.body.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
              Text('تومان', style: T.cap.copyWith(fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }
}

class ServiceFormPage extends StatefulWidget {
  const ServiceFormPage({super.key, this.service});

  final Service? service;

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  late final _name = TextEditingController(text: widget.service?.name ?? '');
  late final _price = TextEditingController(
      text: (widget.service?.price ?? 0) == 0 ? '' : widget.service!.price.toString());
  late final _duration = TextEditingController(text: (widget.service?.duration ?? 60).toString());
  late final _note = TextEditingController(text: widget.service?.note ?? '');
  late String _category = widget.service?.category ?? 'مو';
  String? _error;

  bool get _isEdit => widget.service != null;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _duration.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'نام خدمت را وارد کنید');
      return;
    }
    final price = int.tryParse(_price.text) ?? 0;
    final duration = int.tryParse(_duration.text) ?? 0;
    if (duration <= 0) {
      setState(() => _error = 'مدت خدمت را وارد کنید');
      return;
    }
    final store = AppStore.i;
    if (_isEdit) {
      final s = widget.service!
        ..name = _name.text.trim()
        ..category = _category
        ..price = price
        ..duration = duration
        ..note = _note.text.trim();
      store.updateService(s);
      toast(context, 'خدمت به‌روزرسانی شد');
      Navigator.pop(context);
    } else {
      store.addService(Service(
        id: newId(),
        name: _name.text.trim(),
        category: _category,
        price: price,
        duration: duration,
        note: _note.text.trim(),
      ));
      toast(context, 'خدمت جدید اضافه شد');
      Navigator.pop(context);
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
                title: _isEdit ? 'ویرایش خدمت' : 'تعریف خدمت',
                subtitle: _isEdit ? 'تنظیم قیمت و زمان خدمت' : 'افزودن خدمت به منوی سالن',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    if (_isEdit) ...[
                      GlassPanel(
                        radius: 18,
                        blur: 16,
                        tint: 0.05,
                        borderOpacity: 0.16,
                        gradient: LinearGradient(colors: [
                          C.accent.withValues(alpha: 0.14),
                          C.accent.withValues(alpha: 0.03),
                        ]),
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 16, color: C.accent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'فاکتورهای قبلی تغییر نمی‌کنند؛ تعرفه جدید فقط برای نوبت‌های بعدی اعمال می‌شود.',
                                style: T.cap.copyWith(fontSize: 10.5, height: 1.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    GlassField(label: 'نام خدمت', hint: 'مثلاً رنگ و مش', controller: _name),
                    const SizedBox(height: 10),
                    GlassSelect(
                      label: 'دسته‌بندی',
                      value: _category,
                      icon: serviceIcon(_category),
                      onTap: () async {
                        final v = await pickOptionSheet<String>(
                          context,
                          title: 'دسته‌بندی خدمت',
                          selected: _category,
                          options: serviceCategories
                              .map((c) => (label: c, value: c, hint: null))
                              .toList(),
                        );
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GlassField(
                            label: 'مدت خدمت (دقیقه)',
                            hint: '۶۰',
                            controller: _duration,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.left,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassField(
                            label: 'تعرفه (تومان)',
                            hint: '۰',
                            controller: _price,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.left,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'توضیحات',
                      hint: 'شرح کوتاهی درباره خدمت بنویسید…',
                      controller: _note,
                      maxLines: 3,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: T.cap.copyWith(color: C.rose, fontSize: 11.5)),
                    ],
                    const SizedBox(height: 18),
                    GlassButton(
                      label: _isEdit ? 'ذخیره تغییرات' : 'ذخیره خدمت',
                      icon: Icons.check_rounded,
                      onPressed: _save,
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 10),
                      GlassButton(
                        label: 'حذف خدمت',
                        primary: false,
                        color: C.rose,
                        onPressed: () async {
                          final ok = await confirmSheet(
                            context,
                            title: 'حذف خدمت',
                            message: 'خدمت «${widget.service!.name}» از منو حذف می‌شود.',
                            confirmLabel: 'حذف',
                            danger: true,
                          );
                          if (!ok) return;
                          AppStore.i.deleteService(widget.service!.id);
                          if (context.mounted) Navigator.pop(context);
                        },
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
