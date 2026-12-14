import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'appointment_form_page.dart';
import 'appointments_page.dart';
import 'customer_form_page.dart';
import 'customers_page.dart';
import 'glass.dart';
import 'home_page.dart';
import 'manage_page.dart';
import 'nav.dart';
import 'services_page.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onGoTab: _go),
      const AppointmentsPage(),
      const CustomersPage(),
      const ManagePage(),
    ];

    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != 0) _go(0);
      },
      child: Scaffold(
        extendBody: true,
        body: LiquidBackground(
          child: SafeArea(
            bottom: false,
            child: IndexedStack(index: _tab, children: pages),
          ),
        ),
        bottomNavigationBar: _BottomNav(
          index: _tab,
          onChanged: _go,
          onQuickAdd: () => _quickActions(context),
        ),
      ),
    );
  }

  void _quickActions(BuildContext context) {
    showGlassSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('اقدام سریع', style: T.h2),
          const SizedBox(height: 4),
          Text('چه کاری انجام دهیم؟', style: T.cap),
          const SizedBox(height: 16),
          _quickTile(
            ctx,
            icon: Icons.event_available_rounded,
            title: 'ثبت نوبت جدید',
            subtitle: 'انتخاب مشتری، خدمت و زمان',
            color: C.accent,
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(glassRoute(const AppointmentFormPage()));
            },
          ),
          const SizedBox(height: 9),
          _quickTile(
            ctx,
            icon: Icons.person_add_alt_1_rounded,
            title: 'مشتری جدید',
            subtitle: 'ساخت پروفایل و سابقه مشتری',
            color: C.violet,
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(glassRoute(const CustomerFormPage()));
            },
          ),
          const SizedBox(height: 9),
          _quickTile(
            ctx,
            icon: Icons.design_services_rounded,
            title: 'خدمت جدید',
            subtitle: 'تعریف خدمت، قیمت و مدت زمان',
            color: C.mint,
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(glassRoute(const ServiceFormPage()));
            },
          ),
        ],
      ),
    );
  }

  Widget _quickTile(
    BuildContext ctx, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassPanel(
      radius: 18,
      blur: 14,
      tint: 0.05,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: color.withValues(alpha: 0.15),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title, style: T.h3.copyWith(fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(subtitle, style: T.cap.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, size: 18, color: C.ink3),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.index,
    required this.onChanged,
    required this.onQuickAdd,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onQuickAdd;

  static const _items = [
    (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'خانه'),
    (icon: Icons.calendar_month_outlined, active: Icons.calendar_month_rounded, label: 'نوبت‌ها'),
    (icon: Icons.people_alt_outlined, active: Icons.people_alt_rounded, label: 'مشتریان'),
    (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded, label: 'مدیریت'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(child: _GlassPill(index: index, items: _items, onChanged: onChanged)),
            const SizedBox(width: 10),
            _QuickOrb(onTap: onQuickAdd),
          ],
        ),
      ),
    );
  }
}

class _GlassPill extends StatefulWidget {
  const _GlassPill({required this.index, required this.items, required this.onChanged});

  final int index;
  final List<({IconData icon, IconData active, String label})> items;
  final ValueChanged<int> onChanged;

  @override
  State<_GlassPill> createState() => _GlassPillState();
}

class _GlassPillState extends State<_GlassPill> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26, tileMode: TileMode.decal),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.14),
                        Colors.white.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // liquid light sweep
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => CustomPaint(
                  painter: _SheenPainter(_c.value),
                ),
              ),
            ),
            // rim
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _PillRimPainter()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              child: Row(
                children: List.generate(widget.items.length, (i) {
                  final item = widget.items[i];
                  final sel = i == widget.index;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onChanged(i),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          height: 56,
                          width: sel ? 66 : 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: sel
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.26),
                                      C.accent.withValues(alpha: 0.22),
                                      C.violet.withValues(alpha: 0.14),
                                    ],
                                  )
                                : null,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: sel ? 0.32 : 0),
                              width: 1,
                            ),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                      color: C.accent.withValues(alpha: 0.28),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                sel ? item.active : item.icon,
                                size: 20,
                                color: sel ? Colors.white : C.ink2.withValues(alpha: 0.72),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                style: T.cap.copyWith(
                                  fontSize: 9,
                                  height: 1.1,
                                  fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                                  color: sel ? Colors.white : C.ink2.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillRimPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(0.7), const Radius.circular(34));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.06),
          ],
          stops: const [0.0, 0.35, 0.7, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SheenPainter extends CustomPainter {
  _SheenPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final x = (math.sin(t * 2 * math.pi) * 0.5 + 0.5) * size.width;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final shader = RadialGradient(
      center: Alignment((x / size.width) * 2 - 1, -0.6),
      radius: 1.1,
      colors: [
        Colors.white.withValues(alpha: 0.16),
        Colors.white.withValues(alpha: 0.0),
      ],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _SheenPainter old) => old.t != t;
}

class _QuickOrb extends StatefulWidget {
  const _QuickOrb({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_QuickOrb> createState() => _QuickOrbState();
}

class _QuickOrbState extends State<_QuickOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);
  bool _down = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final pulse = 0.18 + 0.10 * _c.value;
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB9B9FF), Color(0xFF6E6BF5), Color(0xFF8B5BD6)],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: C.accent.withValues(alpha: pulse + 0.22),
                    blurRadius: 26,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 7,
                    left: 14,
                    right: 14,
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.8),
                          Colors.white.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                  ),
                  const Center(
                    child: Icon(Icons.add_rounded, color: Color(0xFF12121E), size: 28),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
