import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../jalali_utils.dart';
import 'glass.dart';
import 'icons.dart';
import 'widgets.dart';

/// Global trigger so any page (e.g. settings) can ask the shell to replay the
/// step-by-step tutorial.
class TutorialRequest {
  TutorialRequest._();
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static void start() => changes.value++;
}

/// One highlighted step of the tutorial.
class TutorialStep {
  const TutorialStep({
    required this.target,
    required this.title,
    required this.body,
    required this.icon,
  });

  final GlobalKey target;
  final String title;
  final String body;
  final AppIconData icon;
}

/// Shows the spotlight tutorial over the current screen.
Future<void> runTutorial(
  BuildContext context,
  List<TutorialStep> steps, {
  VoidCallback? onDone,
}) {
  if (steps.isEmpty) return Future<void>.value();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'آموزش',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, a1, a2) => _TutorialLayer(steps: steps, onDone: onDone),
    transitionBuilder: (ctx, anim, _, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut), child: child),
  );
}

class _TutorialLayer extends StatefulWidget {
  const _TutorialLayer({required this.steps, this.onDone});

  final List<TutorialStep> steps;
  final VoidCallback? onDone;

  @override
  State<_TutorialLayer> createState() => _TutorialLayerState();
}

class _TutorialLayerState extends State<_TutorialLayer>
    with TickerProviderStateMixin {
  int _index = 0;
  Rect _from = Rect.zero;
  Rect _to = Rect.zero;
  Rect? _shown;
  bool _positioned = false;

  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..addListener(() {
      if (mounted) setState(() {});
    });

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _goTo(0, animate: false));
  }

  @override
  void dispose() {
    _move.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Rect _rectFor(GlobalKey key, Size screen) {
    final ctx = key.currentContext;
    final fallback = Rect.fromCenter(
      center: Offset(screen.width / 2, screen.height / 2),
      width: math.min(160, screen.width - 48),
      height: 90,
    );
    if (ctx == null) return fallback;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return fallback;
    final off = box.localToGlobal(Offset.zero);
    if (box.size.width <= 0 || box.size.height <= 0) return fallback;
    return off & box.size;
  }

  void _goTo(int i, {bool animate = true}) {
    if (!mounted || i < 0 || i >= widget.steps.length) return;
    final screen = MediaQuery.sizeOf(context);
    final target = _rectFor(widget.steps[i].target, screen);
    setState(() {
      _index = i;
      _from = _shown ?? target;
      _to = target;
      _positioned = true;
    });
    if (animate) {
      _move.forward(from: 0);
    } else {
      _move.value = 1;
    }
  }

  void _next() {
    if (_index >= widget.steps.length - 1) {
      _finish();
    } else {
      _goTo(_index + 1);
    }
  }

  void _finish() {
    widget.onDone?.call();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final t = Curves.easeOutCubic.transform(_move.value);
    final hole = _positioned ? Rect.lerp(_from, _to, t)! : Rect.zero;
    _shown = hole;
    final step = widget.steps[_index];
    final last = _index == widget.steps.length - 1;

    // Keep the highlighted region fully on screen and padded a little.
    final target = Rect.fromLTRB(
      hole.left.clamp(4.0, size.width - 4),
      hole.top.clamp(4.0, size.height - 4),
      hole.right.clamp(4.0, size.width - 4),
      hole.bottom.clamp(4.0, size.height - 4),
    ).inflate(6);

    final cardW = math.min(size.width - 28, 430.0);
    const estH = 200.0;
    const gap = 16.0;
    final spaceBelow = size.height - target.bottom - 14;
    final spaceAbove = target.top - 14;

    double? cardTop;
    double? cardBottom;
    if (spaceBelow >= estH) {
      cardTop = target.bottom + gap;
    } else if (spaceAbove >= estH) {
      cardBottom = size.height - target.top + gap;
    } else {
      cardBottom = 16;
    }

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => CustomPaint(
                  painter: _SpotlightPainter(
                    hole: target,
                    pulse: Curves.easeInOut.transform(_pulse.value),
                  ),
                ),
              ),
            ),
            Positioned(
              left: (size.width - cardW) / 2,
              top: cardTop,
              bottom: cardBottom,
              width: cardW,
              child: _TutorialCard(
                step: step,
                index: _index,
                total: widget.steps.length,
                isLast: last,
                onSkip: _finish,
                onNext: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialCard extends StatelessWidget {
  const _TutorialCard({
    required this.step,
    required this.index,
    required this.total,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
  });

  final TutorialStep step;
  final int index;
  final int total;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 24,
      blur: 30,
      tint: 0.11,
      borderOpacity: 0.26,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon: step.icon, color: C.accent, size: 38),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(step.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.h3.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('گام ${fa((index + 1).toString())} از ${fa(total.toString())}',
                        style: T.cap.copyWith(fontSize: 11.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(step.body,
              style: T.body2.copyWith(fontSize: 12.5, height: 1.9),
              textAlign: TextAlign.right),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < total; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.only(left: 4),
                  width: i == index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == index
                        ? C.accent
                        : Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text('رد کردن',
                      style: T.body2.copyWith(fontSize: 12.5, color: C.ink2)),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 112,
                child: GlassButton(
                  label: isLast ? 'پایان' : 'ادامه',
                  height: 42,
                  radius: 14,
                  icon: isLast ? Hi.tick : Hi.chevronForward,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({required this.hole, required this.pulse});

  final Rect hole;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final rrect = RRect.fromRectAndRadius(hole, const Radius.circular(24));
    final cut = Path.combine(
      PathOperation.difference,
      full,
      Path()..addRRect(rrect),
    );
    canvas.drawPath(cut, Paint()..color = const Color(0xDB03040A));

    // pulsing halo around the highlighted area (pure stroke, no blur shadow)
    canvas.drawRRect(
      rrect.inflate(3 + 4 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = C.accent.withValues(alpha: 0.22 * (1 - pulse)),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = C.accent.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) =>
      old.hole != hole || old.pulse != pulse;
}
