import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../jalali_utils.dart';
import 'customer_form_page.dart';
import 'customer_profile_page.dart';
import 'glass.dart';
import 'nav.dart';
import 'widgets.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();
  int _filter = 0;
  static const _filters = ['همه', 'وفادار', 'غیرفعال', 'دارای بدهی'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Color _tagColor(String tag) => switch (tag) {
        'وفادار' => C.mint,
        'دارای بدهی' => C.amber,
        'غیرفعال' => C.ink3,
        _ => C.accent,
      };

  @override
  Widget build(BuildContext context) {
    final store = AppStore.i;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final query = _search.text.trim();
        var list = store.customers.where((c) {
          final matchQuery = query.isEmpty ||
              c.name.contains(query) ||
              c.phone.contains(query);
          final matchFilter = switch (_filter) {
            1 => c.tag == 'وفادار',
            2 => c.tag == 'غیرفعال',
            3 => c.balance > 0 || c.tag == 'دارای بدهی',
            _ => true,
          };
          return matchQuery && matchFilter;
        }).toList();

        return Column(
          children: [
            ScreenHeader(
              title: 'مشتریان',
              subtitle: 'دفتر مشتریان سالن',
              trailingIcon: Icons.person_add_alt_1_rounded,
              onTrailing: () => Navigator.of(context).push(glassRoute(const CustomerFormPage())),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                physics: const BouncingScrollPhysics(),
                children: [
                  Row(
                    children: [
                      GlassChip(
                        label: 'مشتری جدید +',
                        selected: true,
                        onTap: () => Navigator.of(context)
                            .push(glassRoute(const CustomerFormPage())),
                      ),
                      const Spacer(),
                      Text('${fa(store.customers.length.toString())} مشتری', style: T.h1.copyWith(fontSize: 20)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassField(
                    label: 'جستجو',
                    hint: 'جستجو با نام یا شماره تماس',
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    prefix: const Icon(Icons.search_rounded, size: 18, color: C.ink3),
                    suffix: _search.text.isEmpty
                        ? null
                        : GestureDetector(
                            onTap: () => setState(_search.clear),
                            child: const Icon(Icons.close_rounded, size: 16, color: C.ink3),
                          ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      children: List.generate(_filters.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: GlassChip(
                            label: _filters[i],
                            selected: _filter == i,
                            onTap: () => setState(() => _filter = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: store.customers.isEmpty ? 'هنوز مشتری ثبت نشده' : 'موردی پیدا نشد',
                      subtitle: store.customers.isEmpty
                          ? 'اولین مشتری را ثبت کنید تا سوابق، بدهی و نوبت‌ها برایش ثبت شود.'
                          : 'فیلتر یا عبارت جستجو را تغییر دهید.',
                      action: store.customers.isEmpty ? 'ثبت مشتری' : null,
                      onAction: () => Navigator.of(context)
                          .push(glassRoute(const CustomerFormPage())),
                    )
                  else
                    ...list.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _CustomerCard(
                            customer: c,
                            tagColor: _tagColor(c.tag),
                            visits: store.visitsOf(c.id),
                            onTap: () => Navigator.of(context).push(
                              glassRoute(CustomerProfilePage(customerId: c.id)),
                            ),
                          ),
                        )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.customer,
    required this.tagColor,
    required this.visits,
    this.onTap,
  });

  final Customer customer;
  final Color tagColor;
  final int visits;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 20,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Avatar(name: customer.name, photo: customer.photo, size: 46),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.h3.copyWith(fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  customer.phone.isEmpty ? 'بدون شماره تماس' : fa(customer.phone),
                  style: T.cap.copyWith(fontSize: 10.5),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(label: customer.tag, color: tagColor),
              const SizedBox(height: 4),
              Text('${fa(visits.toString())} مراجعه',
                  style: T.cap.copyWith(fontSize: 9.5), textAlign: TextAlign.left),
            ],
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_left_rounded, size: 17, color: C.ink3),
        ],
      ),
    );
  }
}
