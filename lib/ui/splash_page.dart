import 'dart:async';

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/store.dart';
import 'glass.dart';
import 'login_page.dart';
import 'nav.dart';
import 'onboarding_page.dart';
import 'shell.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _timer = Timer(const Duration(seconds: 5), _go);
  }

  void _go() {
    if (!mounted) return;
    final store = AppStore.i;
    final Widget next;
    if (!store.loggedIn) {
      next = const LoginPage();
    } else if (!store.hasSalon) {
      next = const OnboardingPage();
    } else {
      next = const Shell();
    }
    Navigator.of(context).pushReplacement(glassRoute(next));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final appear = Curves.easeOutCubic.transform((t / 0.45).clamp(0.0, 1.0));
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: appear,
                    child: Transform.scale(
                      scale: 0.82 + 0.18 * appear,
                      child: const _SplashMark(),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Opacity(
                    opacity: appear,
                    child: Column(
                      children: [
                        Text('آریاشیار',
                            style: T.display.copyWith(fontSize: 34, letterSpacing: 1)),
                        const SizedBox(height: 8),
                        Text('دستیار سالن زیبایی و آرایش',
                            style: T.body2.copyWith(color: C.ink2, letterSpacing: 0.4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 46),
                  SizedBox(
                    width: 148,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: Stack(
                        children: [
                          Container(height: 3, color: Colors.white.withValues(alpha: 0.08)),
                          FractionallySizedBox(
                            widthFactor: Curves.easeInOut.transform(t),
                            child: Container(
                              height: 3,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [C.violet, C.accent]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('در حال آماده‌سازی سالن شما…', style: T.cap),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('کاملاً آفلاین • داده‌ها روی گوشی شما',
                  style: T.cap.copyWith(fontSize: 10.5, color: C.ink3)),
              const SizedBox(height: 6),
              Text('ساخته شده با عشق یزدان منوچهری',
                  style: T.cap.copyWith(fontSize: 10, color: C.ink3.withValues(alpha: 0.7))),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4B44C9), Color(0xFF8B5BD6)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.4),
        boxShadow: [
          BoxShadow(color: C.accent.withValues(alpha: 0.45), blurRadius: 46, spreadRadius: 2),
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 12)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 10,
            left: 22,
            right: 22,
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.white.withValues(alpha: 0),
                  Colors.white.withValues(alpha: 0.75),
                  Colors.white.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
          const Center(
            child: Icon(Icons.content_cut_rounded, size: 46, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
