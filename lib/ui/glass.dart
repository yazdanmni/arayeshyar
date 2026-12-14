import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';

/// ---- Animated liquid background -----------------------------------------
class LiquidBackground extends StatefulWidget {
  const LiquidBackground({super.key, required this.child});
  final Widget child;

  @override
  State<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends State<LiquidBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: C.bg),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(painter: _BlobPainter(_c.value)),
          ),
        ),
        // subtle vertical darkening for depth
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x0005060D), Color(0x66000000), Color(0xCC05060D)],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BlobPainter extends CustomPainter {
  _BlobPainter(this.t);
  final double t;

  void _blob(Canvas canvas, Size size, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = ui.Gradient.radial(center, radius, [
        color.withValues(alpha: 0.55),
        color.withValues(alpha: 0.18),
        color.withValues(alpha: 0.0),
      ], [0.0, 0.45, 1.0]);
    canvas.drawRect(rect, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * math.pi;
    final w = size.width;
    final h = size.height;
    _blob(
      canvas,
      size,
      Offset(w * (0.18 + 0.06 * math.sin(a)), h * (0.10 + 0.03 * math.cos(a))),
      w * 0.95,
      const Color(0xFF3B34B8),
    );
    _blob(
      canvas,
      size,
      Offset(w * (0.92 + 0.05 * math.cos(a * 0.8)), h * (0.34 + 0.04 * math.sin(a * 1.2))),
      w * 0.72,
      const Color(0xFF6B2B86),
    );
    _blob(
      canvas,
      size,
      Offset(w * (0.30 + 0.05 * math.sin(a * 0.6 + 1)), h * (0.98 + 0.02 * math.cos(a))),
      w * 0.85,
      const Color(0xFF0E5A55),
    );
    _blob(
      canvas,
      size,
      Offset(w * (0.75 + 0.04 * math.cos(a * 1.4)), h * (0.72 + 0.03 * math.sin(a * 0.9))),
      w * 0.55,
      const Color(0xFF1F2A6B),
    );
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) => old.t != t;
}

/// ---- Glass panel ---------------------------------------------------------
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.all(16),
    this.blur = 22,
    this.tint = 0.055,
    this.borderOpacity = 0.16,
    this.gradient,
    this.onTap,
    this.onTapDown,
    this.width,
    this.height,
    this.glow,
    this.specular = true,
    this.margin,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final double tint;
  final double borderOpacity;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final VoidCallback? onTapDown;
  final double? width;
  final double? height;
  final Color? glow;
  final bool specular;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    Widget panel = ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: br,
            gradient: gradient ??
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: tint + 0.035),
                    Colors.white.withValues(alpha: tint * 0.45),
                  ],
                ),
          ),
          child: child,
        ),
      ),
    );

    panel = Stack(
      children: [
        panel,
        if (specular)
          Positioned(
            top: 0.8,
            left: radius * 0.8,
            right: radius * 0.8,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.white.withValues(alpha: 0.0),
                  Colors.white.withValues(alpha: 0.55),
                  Colors.white.withValues(alpha: 0.0),
                ]),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RimPainter(br, borderOpacity),
            ),
          ),
        ),
      ],
    );

    panel = Container(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          if (glow != null)
            BoxShadow(color: glow!.withValues(alpha: 0.22), blurRadius: 34, spreadRadius: 1),
        ],
      ),
      child: panel,
    );

    if (onTap != null) {
      panel = _Pressable(onTap: onTap!, onTapDown: onTapDown, child: panel);
    }
    return margin == null ? panel : Padding(padding: margin!, child: panel);
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter(this.br, this.opacity);
  final BorderRadius br;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = br.toRRect(rect).deflate(0.6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        [
          Colors.white.withValues(alpha: opacity),
          Colors.white.withValues(alpha: opacity * 0.25),
          Colors.white.withValues(alpha: opacity * 0.6),
          Colors.white.withValues(alpha: opacity * 0.12),
        ],
        [0.0, 0.35, 0.72, 1.0],
      );
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _RimPainter old) =>
      old.br != br || old.opacity != opacity;
}

class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap, this.onTapDown});
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onTapDown;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => _down = true);
        widget.onTapDown?.call();
      },
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// ---- Buttons -------------------------------------------------------------
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 54,
    this.primary = true,
    this.loading = false,
    this.radius = 18,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final bool primary;
  final bool loading;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final base = color ?? C.accent;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0B0C14)),
          )
        else if (icon != null) ...[
          Icon(icon, size: 19, color: primary ? const Color(0xFF0B0C14) : C.ink),
          const SizedBox(width: 8),
        ],
        if (!loading)
          Text(
            label,
            style: T.h3.copyWith(
              color: primary ? const Color(0xFF0B0C14) : C.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );

    final content = primary
        ? Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(base, Colors.white, 0.16)!, base],
              ),
              boxShadow: [
                BoxShadow(
                  color: base.withValues(alpha: enabled ? 0.38 : 0.12),
                  blurRadius: 26,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1),
            ),
            child: child,
          )
        : GlassPanel(
            height: height,
            radius: radius,
            blur: 18,
            tint: 0.07,
            padding: EdgeInsets.zero,
            child: Center(child: child),
          );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: SizedBox(
        height: height,
        child: _Pressable(
          onTap: enabled ? onPressed! : () {},
          child: content,
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.color,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final w = GlassPanel(
      width: size,
      height: size,
      radius: size / 2,
      blur: 16,
      tint: 0.06,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Center(child: Icon(icon, size: size * 0.45, color: color ?? C.ink)),
    );
    return tooltip == null ? w : Tooltip(message: tooltip!, child: w);
  }
}

/// ---- Inputs --------------------------------------------------------------
class GlassField extends StatelessWidget {
  const GlassField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.prefix,
    this.suffix,
    this.textAlign = TextAlign.right,
    this.obscure = false,
    this.enabled = true,
    this.onTap,
    this.readOnly = false,
    this.inputFormatters,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final Widget? suffix;
  final TextAlign textAlign;
  final bool obscure;
  final bool enabled;
  final VoidCallback? onTap;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 18,
      blur: 14,
      tint: 0.045,
      borderOpacity: 0.11,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: T.label, textAlign: TextAlign.right),
          const SizedBox(height: 2),
          Row(
            children: [
              if (prefix != null) ...[prefix!, const SizedBox(width: 8)],
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  maxLines: maxLines,
                  onChanged: onChanged,
                  enabled: enabled,
                  readOnly: readOnly,
                  onTap: onTap,
                  obscureText: obscure,
                  textAlign: textAlign,
                  textDirection: textAlign == TextAlign.left
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  inputFormatters: inputFormatters,
                  style: T.body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w500),
                  cursorColor: C.accent,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: T.body2.copyWith(color: C.ink3.withValues(alpha: 0.7)),
                  ),
                ),
                ),
              ),
              if (suffix != null) ...[const SizedBox(width: 8), suffix!],
            ],
          ),
        ],
      ),
    );
  }
}

class GlassSelect extends StatelessWidget {
  const GlassSelect({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
    this.valueColor,
    this.placeholder = 'انتخاب کنید',
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? valueColor;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 18,
      blur: 14,
      tint: 0.045,
      borderOpacity: 0.11,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      onTap: onTap,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: C.ink3),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: T.label, textAlign: TextAlign.right),
                const SizedBox(height: 2),
                Text(
                  value ?? placeholder,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.body.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: value == null ? C.ink3 : (valueColor ?? C.ink),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: C.ink3),
        ],
      ),
    );
  }
}

class GlassChip extends StatelessWidget {
  const GlassChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.color,
    this.icon,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final base = color ?? C.accent;
    return GlassPanel(
      radius: 100,
      blur: 12,
      tint: selected ? 0.10 : 0.04,
      borderOpacity: selected ? 0.30 : 0.10,
      gradient: selected
          ? LinearGradient(colors: [
              base.withValues(alpha: 0.30),
              base.withValues(alpha: 0.12),
            ])
          : null,
      padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 14, vertical: dense ? 6 : 9),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: selected ? base : C.ink2),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: T.body.copyWith(
              fontSize: dense ? 11.5 : 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? Colors.white : C.ink2,
            ),
          ),
        ],
      ),
    );
  }
}

class GlassSegmented extends StatelessWidget {
  const GlassSegmented({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 100,
      blur: 18,
      tint: 0.05,
      borderOpacity: 0.12,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: List.generate(items.length, (i) {
          final sel = i == index;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: sel
                      ? const LinearGradient(colors: [Color(0xFF5B58C8), Color(0xFF423CA8)])
                      : null,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: sel ? 0.22 : 0),
                    width: 1,
                  ),
                  boxShadow: sel
                      ? [
                          BoxShadow(
                            color: C.accentDeep.withValues(alpha: 0.5),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  items[i],
                  style: T.body.copyWith(
                    fontSize: 12.5,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                    color: sel ? Colors.white : C.ink2,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// ---- Misc ---------------------------------------------------------------
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.28), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.cap.copyWith(
                    color: color, fontSize: 10.5, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(4, 0, 4, 10),
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Text(title, style: T.h2, textAlign: TextAlign.right)),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: Text(action!, style: T.cap.copyWith(fontSize: 11, color: C.ink2)),
              ),
            ),
        ],
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.onTrailing,
    this.trailingIcon,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final VoidCallback? onTrailing;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            GlassIconButton(
              icon: Icons.arrow_back_rounded,
              size: 42,
              onTap: onBack,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title, style: T.h1, textAlign: TextAlign.right),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: T.cap, textAlign: TextAlign.right, maxLines: 2),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (trailingIcon != null) ...[
            const SizedBox(width: 12),
            GlassIconButton(icon: trailingIcon!, size: 42, onTap: onTrailing),
          ],
        ],
      ),
    );
  }
}

/// Empty state
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [
                C.accent.withValues(alpha: 0.24),
                C.violet.withValues(alpha: 0.10),
              ]),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Icon(icon, color: C.accent, size: 26),
          ),
          const SizedBox(height: 14),
          Text(title, style: T.h3, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!,
                style: T.cap.copyWith(height: 1.8), textAlign: TextAlign.center),
          ],
          if (action != null) ...[
            const SizedBox(height: 16),
            GlassChip(label: action!, selected: true, onTap: onAction),
          ],
        ],
      ),
    );
  }
}

/// Simple glass sheet wrapper used across the app
Future<R?> showGlassSheet<R>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  return showModalBottomSheet<R>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    isDismissible: dismissible,
    enableDrag: dismissible,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: GlassPanel(
              radius: 28,
              blur: 30,
              tint: 0.09,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 14),
                  builder(ctx),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

void toast(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              size: 18, color: error ? C.rose : C.mint),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: T.body.copyWith(fontSize: 12.5))),
        ],
      ),
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    ),
  );
}
