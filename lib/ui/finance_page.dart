import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'pickers.dart';
import 'widgets.dart';

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final low = store.stock.where((s) => s.low).toList();
        final txns = store.txns.take(12).toList();
        final productSales = store.txns
            .where((t) => t.income && t.category == 'فروش محصول')
            .fold<int>(0, (p, e) => p + e.amount);

        return Scaffold(
          body: LiquidBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'مالی و موجودی',
                    subtitle: 'تراکنش‌ها، فروش و موجودی سالن',
                    onBack: () => Navigator.pop(context),
                    trailingIcon: Icons.add_rounded,
                    onTrailing: () => _addTxnSheet(context),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [Color(0xFF3B369E), Color(0xFF2A2470)],
                            ),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                            boxShadow: [
                              BoxShadow(
                                  color: const Color(0xFF4A44C4).withValues(alpha: 0.32),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12)),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    child: Text(jMonthTitle(DateTime.now()),
                                        style: T.cap.copyWith(
                                            fontSize: 9.5, color: Colors.white70)),
                                  ),
                                  const Spacer(),
                                  Text('سود خالص ماه',
                                      style: T.cap.copyWith(
                                          fontSize: 11, color: Colors.white70)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('تومان',
                                        style: T.cap.copyWith(
                                            fontSize: 10, color: Colors.white70)),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(money(store.monthProfit),
                                      style: T.display.copyWith(
                                          fontSize: 27, color: Colors.white, height: 1.1)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text('درآمد ${money(store.monthIncome)}',
                                      style: T.cap.copyWith(
                                          fontSize: 10, color: C.mint)),
                                  const SizedBox(width: 12),
                                  Text('هزینه ${money(store.monthExpense)}',
                                      style: T.cap.copyWith(
                                          fontSize: 10, color: C.rose)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'فروش محصولات',
                                value: money(productSales),
                                color: C.mint,
                                icon: Icons.shopping_bag_outlined,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: StatCard(
                                label: 'نوبت انجام‌شده',
                                value: fa(store.monthDoneCount.toString()),
                                unit: 'نوبت در این ماه',
                                color: C.accent,
                                icon: Icons.check_circle_outline_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SectionTitle(
                          title: 'موجودی انبار',
                          action: 'افزودن کالا',
                          onAction: () => _addStockSheet(context),
                        ),
                        if (store.stock.isEmpty)
                          EmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: 'انبار خالی است',
                            subtitle: 'کالاهای مصرفی را ثبت کنید تا هنگام کم شدن هشدار بگیرید.',
                            action: 'افزودن کالا',
                            onAction: () => _addStockSheet(context),
                          )
                        else ...[
                          if (low.isNotEmpty) ...[
                            ...low.map((s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: GlassPanel(
                                    radius: 18,
                                    blur: 16,
                                    tint: 0.05,
                                    borderOpacity: 0.16,
                                    gradient: LinearGradient(colors: [
                                      C.amber.withValues(alpha: 0.12),
                                      C.amber.withValues(alpha: 0.02),
                                    ]),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 11),
                                    child: Row(
                                      children: [
                                        const IconBadge(
                                            icon: Icons.warning_amber_rounded, color: C.amber),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(s.name,
                                                  style: T.h3.copyWith(fontSize: 13)),
                                              Text(
                                                  'حد هشدار ${fa(s.minQty.toString())} ${s.unit}',
                                                  style: T.cap.copyWith(fontSize: 10)),
                                            ],
                                          ),
                                        ),
                                        Text('${fa(s.qty.toString())} ${s.unit}',
                                            style: T.body.copyWith(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: C.amber)),
                                      ],
                                    ),
                                  ),
                                )),
                            const SizedBox(height: 4),
                          ],
                          ...store.stock.where((s) => !s.low).map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassPanel(
                                  radius: 18,
                                  blur: 16,
                                  tint: 0.045,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                  onTap: () => _editStockSheet(context, s),
                                  child: Row(
                                    children: [
                                      const IconBadge(
                                          icon: Icons.inventory_2_outlined, color: C.blue),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(s.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.right,
                                            style: T.h3.copyWith(fontSize: 13)),
                                      ),
                                      Text('${fa(s.qty.toString())} ${s.unit}',
                                          style: T.body.copyWith(
                                              fontSize: 12.5, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              )),
                        ],
                        const SizedBox(height: 18),
                        SectionTitle(
                          title: 'آخرین تراکنش‌ها',
                          action: 'تراکنش جدید',
                          onAction: () => _addTxnSheet(context),
                        ),
                        if (txns.isEmpty)
                          EmptyState(
                            icon: Icons.receipt_long_rounded,
                            title: 'تراکنشی ثبت نشده',
                            subtitle: 'خرید مواد یا فروش محصول را ثبت کنید تا سود دقیق محاسبه شود.',
                            action: 'ثبت تراکنش',
                            onAction: () => _addTxnSheet(context),
                          )
                        else
                          ...txns.map((t) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassPanel(
                                  radius: 18,
                                  blur: 16,
                                  tint: 0.045,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                  onTap: () async {
                                    final ok = await confirmSheet(
                                      context,
                                      title: 'حذف تراکنش',
                                      message: 'تراکنش «${t.title}» حذف شود؟',
                                      confirmLabel: 'حذف',
                                      danger: true,
                                    );
                                    if (ok) store.deleteTxn(t.id);
                                  },
                                  child: Row(
                                    children: [
                                      IconBadge(
                                        icon: t.income
                                            ? Icons.south_west_rounded
                                            : Icons.north_east_rounded,
                                        color: t.income ? C.mint : C.rose,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(t.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: T.h3.copyWith(fontSize: 13)),
                                            Text(
                                                '${jDate(parseDayKey(t.day))}${t.category.isEmpty ? '' : ' • ${t.category}'}',
                                                style: T.cap.copyWith(fontSize: 10)),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${t.income ? '+' : '-'}${money(t.amount)}',
                                        style: T.body.copyWith(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: t.income ? C.mint : C.rose),
                                      ),
                                    ],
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

  void _addTxnSheet(BuildContext context) {
    final title = TextEditingController();
    final amount = TextEditingController();
    var income = true;
    var date = DateTime.now();

    showGlassSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('تراکنش جدید', style: T.h2),
            const SizedBox(height: 12),
            GlassSegmented(
              items: const ['درآمد', 'هزینه'],
              index: income ? 0 : 1,
              onChanged: (i) => setState(() => income = i == 0),
            ),
            const SizedBox(height: 10),
            GlassField(label: 'عنوان', hint: 'مثلاً خرید رنگ مو', controller: title),
            const SizedBox(height: 10),
            GlassField(
              label: 'مبلغ (تومان)',
              hint: '۰',
              controller: amount,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.left,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 10),
            GlassSelect(
              label: 'تاریخ',
              value: jDateFull(date),
              icon: Icons.calendar_today_rounded,
              onTap: () async {
                final d = await pickJalaliDate(ctx, initial: date);
                if (d != null) setState(() => date = d);
              },
            ),
            const SizedBox(height: 16),
            GlassButton(
              label: 'ذخیره تراکنش',
              icon: Icons.check_rounded,
              onPressed: () {
                if (title.text.trim().isEmpty || (int.tryParse(amount.text) ?? 0) <= 0) {
                  toast(ctx, 'عنوان و مبلغ را کامل کنید', error: true);
                  return;
                }
                AppStore.i.addTxn(Txn(
                  id: newId(),
                  title: title.text.trim(),
                  amount: int.tryParse(amount.text) ?? 0,
                  day: dayKey(date),
                  income: income,
                  category: income ? 'فروش محصول' : 'خرید مواد',
                ));
                Navigator.pop(ctx);
              },
            ),
          ],
        );
      }),
    );
  }

  void _addStockSheet(BuildContext context) {
    final name = TextEditingController();
    final qty = TextEditingController();
    final minQty = TextEditingController();
    final unit = TextEditingController(text: 'عدد');

    showGlassSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('افزودن کالا', style: T.h2),
          const SizedBox(height: 12),
          GlassField(label: 'نام کالا', hint: 'مثلاً اکسیدان ۶٪', controller: name),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GlassField(
                  label: 'موجودی',
                  hint: '۰',
                  controller: qty,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.left,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlassField(
                  label: 'حد هشدار',
                  hint: '۰',
                  controller: minQty,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.left,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GlassField(label: 'واحد', hint: 'عدد / لیتر / بسته', controller: unit),
          const SizedBox(height: 16),
          GlassButton(
            label: 'ذخیره کالا',
            icon: Icons.check_rounded,
            onPressed: () {
              if (name.text.trim().isEmpty) {
                toast(ctx, 'نام کالا را وارد کنید', error: true);
                return;
              }
              AppStore.i.addStock(StockItem(
                id: newId(),
                name: name.text.trim(),
                qty: int.tryParse(qty.text) ?? 0,
                minQty: int.tryParse(minQty.text) ?? 0,
                unit: unit.text.trim().isEmpty ? 'عدد' : unit.text.trim(),
              ));
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  void _editStockSheet(BuildContext context, StockItem s) {
    final qty = TextEditingController(text: s.qty.toString());
    showGlassSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.name, style: T.h2, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('به‌روزرسانی موجودی', style: T.cap),
          const SizedBox(height: 14),
          GlassField(
            label: 'موجودی فعلی',
            controller: qty,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.left,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          GlassButton(
            label: 'ذخیره',
            onPressed: () {
              s.qty = int.tryParse(qty.text) ?? s.qty;
              AppStore.i.updateStock(s);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}
