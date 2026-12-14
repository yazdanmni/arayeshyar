import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'nav.dart';
import 'pickers.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _filter = 'همه';

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final list = _filter == 'همه'
            ? store.gallery
            : store.gallery.where((g) => g.category == _filter).toList();
        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'گالری نمونه‌کارها',
                    subtitle: 'بهترین کارهای سالن',
                    onBack: () => Navigator.pop(context),
                    trailingIcon: Icons.add_photo_alternate_outlined,
                    onTrailing: () =>
                        Navigator.of(context).push(glassRoute(const GalleryAddPage())),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        Row(
                          children: [
                            GlassChip(
                              label: 'افزودن نمونه‌کار +',
                              selected: true,
                              onTap: () => Navigator.of(context)
                                  .push(glassRoute(const GalleryAddPage())),
                            ),
                            const Spacer(),
                            Text('${fa(store.gallery.length.toString())} نمونه‌کار',
                                style: T.h1.copyWith(fontSize: 18)),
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
                            icon: Icons.photo_library_outlined,
                            title: 'گالری خالی است',
                            subtitle:
                                'از نمونه‌کارهای خود عکس بگیرید و با دسته‌بندی ذخیره کنید.',
                            action: 'افزودن نمونه‌کار',
                            onAction: () => Navigator.of(context)
                                .push(glassRoute(const GalleryAddPage())),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.82,
                            ),
                            itemBuilder: (_, i) => _GalleryCard(
                              item: list[i],
                              onTap: () => _openItem(context, list[i]),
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

  void _openItem(BuildContext context, GalleryItem g) {
    showGlassSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 1,
              child: File(g.path).existsSync()
                  ? Image.file(File(g.path), fit: BoxFit.cover)
                  : Container(color: Colors.white10),
            ),
          ),
          const SizedBox(height: 12),
          Text(g.title, style: T.h2, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            '${g.category}${g.createdAt == null ? '' : ' • ${jDate(g.createdAt!)}'}',
            style: T.cap,
          ),
          if (g.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(g.note, style: T.body2.copyWith(fontSize: 12), textAlign: TextAlign.center),
          ],
          const SizedBox(height: 16),
          GlassButton(
            label: 'حذف نمونه‌کار',
            primary: false,
            color: C.rose,
            onPressed: () async {
              final ok = await confirmSheet(
                ctx,
                title: 'حذف نمونه‌کار',
                message: 'این تصویر از گالری حذف می‌شود.',
                confirmLabel: 'حذف',
                danger: true,
              );
              if (!ok) return;
              AppStore.i.deleteGallery(g.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({required this.item, this.onTap});

  final GalleryItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final file = File(item.path);
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.14,
      padding: const EdgeInsets.all(6),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: file.existsSync()
                  ? Image.file(file, fit: BoxFit.cover, width: double.infinity)
                  : Container(
                      color: Colors.white.withValues(alpha: 0.05),
                      child: const Icon(Icons.image_not_supported_outlined, color: C.ink3),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.h3.copyWith(fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  '${item.category}${item.createdAt == null ? '' : ' • ${jDate(item.createdAt!)}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.cap.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class GalleryAddPage extends StatefulWidget {
  const GalleryAddPage({super.key});

  @override
  State<GalleryAddPage> createState() => _GalleryAddPageState();
}

class _GalleryAddPageState extends State<GalleryAddPage> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  String _category = 'مو';
  String _path = '';
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 90,
      );
      if (x == null) return;
      final path = await AppStore.i.saveImage(File(x.path));
      if (mounted) setState(() => _path = path);
    } catch (_) {
      if (mounted) toast(context, 'انتخاب تصویر ممکن نشد', error: true);
    }
  }

  void _save() {
    if (_path.isEmpty) {
      setState(() => _error = 'یک تصویر انتخاب کنید');
      return;
    }
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'عنوان نمونه‌کار را وارد کنید');
      return;
    }
    AppStore.i.addGallery(GalleryItem(
      id: newId(),
      title: _title.text.trim(),
      category: _category,
      path: _path,
      note: _note.text.trim(),
      createdAt: DateTime.now(),
    ));
    toast(context, 'نمونه‌کار منتشر شد');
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
                title: 'افزودن نمونه‌کار',
                subtitle: 'انتشار یک کار تازه در گالری',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                  children: [
                    GlassPanel(
                      radius: 24,
                      blur: 22,
                      tint: 0.06,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pick,
                            child: Container(
                              height: 190,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: Colors.white.withValues(alpha: 0.04),
                                border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12), width: 1),
                              ),
                              child: _path.isEmpty
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(16),
                                            color: C.accent.withValues(alpha: 0.14),
                                            border: Border.all(
                                                color: C.accent.withValues(alpha: 0.26)),
                                          ),
                                          child: const Icon(Icons.add_photo_alternate_outlined,
                                              color: C.accent, size: 24),
                                        ),
                                        const SizedBox(height: 10),
                                        Text('تصویر نمونه‌کار را اضافه کنید', style: T.h3),
                                        const SizedBox(height: 4),
                                        Text('یک عکس روشن و واضح از نتیجه کار انتخاب کنید',
                                            style: T.cap.copyWith(fontSize: 10.5),
                                            textAlign: TextAlign.center),
                                      ],
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child: Image.file(File(_path),
                                          fit: BoxFit.cover, width: double.infinity),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          GlassChip(
                            label: _path.isEmpty ? 'انتخاب از گالری گوشی' : 'تغییر تصویر',
                            icon: Icons.photo_library_outlined,
                            onTap: _pick,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassField(label: 'عنوان *', hint: 'مثلاً بالیاژ دودی', controller: _title),
                    const SizedBox(height: 10),
                    GlassSelect(
                      label: 'دسته‌بندی',
                      value: _category,
                      icon: Icons.sell_outlined,
                      onTap: () async {
                        final v = await pickOptionSheet<String>(
                          context,
                          title: 'دسته‌بندی نمونه‌کار',
                          selected: _category,
                          options: serviceCategories
                              .map((c) => (label: c, value: c, hint: null))
                              .toList(),
                        );
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'توضیحات',
                      hint: 'درباره تکنیک یا نتیجه کار بنویسید…',
                      controller: _note,
                      maxLines: 3,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: T.cap.copyWith(color: C.rose, fontSize: 11.5)),
                    ],
                    const SizedBox(height: 18),
                    GlassButton(
                      label: 'انتشار نمونه‌کار',
                      icon: Icons.upload_rounded,
                      onPressed: _save,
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
