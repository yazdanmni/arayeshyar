import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'glass.dart';

/// Animated light sweep used by all loading placeholders. Pure glass look —
/// no drop shadows, only soft translucent shapes.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value * 2.4 - 1.2;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(t - 0.55, 0),
            end: Alignment(t + 0.55, 0),
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.55),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(bounds),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Rounded placeholder block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 10,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        color: Colors.white.withValues(alpha: 0.065),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
    );
  }
}

/// Skeleton that mirrors the home page layout while data warms up.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        padding: Layout.page(context, top: 10, bottom: 140),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Row(
            children: [
              const SkeletonBox(height: 42, circle: true),
              const SizedBox(width: 10),
              const SkeletonBox(height: 42, circle: true),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  SkeletonBox(width: 96, height: 18, radius: 8),
                  SizedBox(height: 7),
                  SkeletonBox(width: 132, height: 11, radius: 6),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: const [
              SkeletonBox(width: 66, height: 30, radius: 100),
              Spacer(),
              SkeletonBox(width: 148, height: 22, radius: 8),
            ],
          ),
          const SizedBox(height: 16),
          const SkeletonBox(height: 154, radius: 26),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: SkeletonBox(height: 88, radius: 20)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 88, radius: 20)),
              SizedBox(width: 8),
              Expanded(child: SkeletonBox(height: 88, radius: 20)),
            ],
          ),
          const SizedBox(height: 18),
          const SkeletonBox(height: 214, radius: 24),
          const SizedBox(height: 22),
          const SkeletonBox(width: 120, height: 16, radius: 8),
          const SizedBox(height: 12),
          for (var i = 0; i < 3; i++) ...[
            const SkeletonBox(height: 76, radius: 20),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Compact skeleton rows for sheets and secondary lists.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({super.key, this.count = 4, this.height = 58});

  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          count,
          (i) => Padding(
            padding: EdgeInsets.only(bottom: i == count - 1 ? 0 : 10),
            child: GlassPanel(
              radius: 16,
              blur: 12,
              tint: 0.035,
              borderOpacity: 0.08,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  const SkeletonBox(height: 36, radius: 12),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        SkeletonBox(width: 120, height: 12, radius: 6),
                        SizedBox(height: 7),
                        SkeletonBox(width: 78, height: 10, radius: 5),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple centered loading spinner kept for small inline states.
class GlassLoader extends StatelessWidget {
  const GlassLoader({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(strokeWidth: 2, color: C.accent),
    );
  }
}
