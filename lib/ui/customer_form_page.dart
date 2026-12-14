import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import 'glass.dart';
import 'pickers.dart';
import 'widgets.dart';

class CustomerFormPage extends StatefulWidget {
  const CustomerFormPage({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  late final _name = TextEditingController(text: widget.customer?.name ?? '');
  late final _phone = TextEditingController(text: widget.customer?.phone ?? '');
  late final _note = TextEditingController(text: widget.customer?.note ?? '');
  late final _balance = TextEditingController(
      text: widget.customer == null || widget.customer!.balance == 0
          ? ''
          : widget.customer!.balance.toString());
  late String _tag = widget.customer?.tag ?? 'فعال';
  late String _photo = widget.customer?.photo ?? '';
  String? _error;

  bool get _isEdit => widget.customer != null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 88,
      );
      if (x == null) return;
      final path = await AppStore.i.saveImage(File(x.path));
      if (mounted) setState(() => _photo = path);
    } catch (e) {
      if (mounted) toast(context, 'انتخاب تصویر ممکن نشد', error: true);
    }
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'نام مشتری را وارد کنید');
      return;
    }
    final store = AppStore.i;
    if (_isEdit) {
      final c = widget.customer!
        ..name = _name.text.trim()
        ..phone = _phone.text.trim()
        ..tag = _tag
        ..note = _note.text.trim()
        ..photo = _photo
        ..balance = int.tryParse(_balance.text) ?? 0;
      store.updateCustomer(c);
      Navigator.pop(context, c);
    } else {
      final c = Customer(
        id: newId(),
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        tag: _tag,
        note: _note.text.trim(),
        photo: _photo,
        balance: int.tryParse(_balance.text) ?? 0,
        createdAt: DateTime.now(),
      );
      store.addCustomer(c);
      Navigator.pop(context, c);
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
                title: _isEdit ? 'ویرایش مشتری' : 'ثبت مشتری',
                subtitle: _isEdit ? 'به‌روزرسانی پروفایل مشتری' : 'ایجاد پروفایل مشتری جدید',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    GlassPanel(
                      radius: 24,
                      blur: 22,
                      tint: 0.06,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.bottomLeft,
                            children: [
                              Avatar(name: _name.text.isEmpty ? 'م' : _name.text, photo: _photo, size: 88),
                              GestureDetector(
                                onTap: _pickPhoto,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                        colors: [C.accent, C.accent2]),
                                    border: Border.all(color: C.bg, width: 2),
                                  ),
                                  child: const Icon(Icons.add_rounded,
                                      size: 16, color: Color(0xFF0B0C14)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GlassChip(
                            label: _photo.isEmpty ? 'افزودن تصویر' : 'تغییر تصویر',
                            icon: Icons.photo_camera_back_outlined,
                            onTap: _pickPhoto,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassField(
                      label: 'نام و نام خانوادگی *',
                      hint: 'نام مشتری',
                      controller: _name,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'شماره تماس',
                      hint: '۰۹۱۲ ۰۰۰ ۰۰۰۰',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 10),
                    GlassSelect(
                      label: 'دسته‌بندی',
                      value: _tag,
                      icon: Icons.sell_outlined,
                      onTap: () async {
                        final v = await pickOptionSheet<String>(
                          context,
                          title: 'دسته‌بندی مشتری',
                          selected: _tag,
                          options: customerTags
                              .map((t) => (label: t, value: t, hint: null))
                              .toList(),
                        );
                        if (v != null) setState(() => _tag = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'بدهی / بستانکاری (تومان)',
                      hint: '۰',
                      controller: _balance,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.left,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))],
                    ),
                    const SizedBox(height: 10),
                    GlassField(
                      label: 'یادداشت اختصاصی',
                      hint: 'ترجیحات مشتری، حساسیت‌ها یا توضیحات…',
                      controller: _note,
                      maxLines: 4,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: T.cap.copyWith(color: C.rose, fontSize: 11.5)),
                    ],
                    const SizedBox(height: 18),
                    GlassButton(
                      label: _isEdit ? 'ذخیره تغییرات' : 'ذخیره مشتری',
                      icon: Icons.check_rounded,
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
