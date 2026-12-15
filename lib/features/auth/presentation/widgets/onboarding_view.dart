import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/crave_logo.dart';
import '../../../../core/widgets/page_dots.dart';
import '../../../../core/widgets/primary_button.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.icon,
    required this.extras,
    required this.title,
    required this.text,
  });

  final String icon;
  final List<String> extras;
  final String title;
  final String text;
}

/// Swipeable intro slides, used for both the customer and the rider.
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    required this.slides,
    required this.onFinish,
    this.badge,
  });

  final List<OnboardingSlide> slides;
  final VoidCallback onFinish;
  final String? badge;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == widget.slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onFinish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: CraveLogo(height: 32),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _SlideContent(
                  slide: widget.slides[i],
                  badge: widget.badge,
                ),
              ),
            ),
            PageDots(count: widget.slides.length, index: _index),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  PrimaryButton(label: _isLast ? 'Get Started' : 'Continue', onPressed: _next),
                  const SizedBox(height: 10),
                  PrimaryButton(label: 'Skip', yellow: true, onPressed: widget.onFinish),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({required this.slide, this.badge});

  final OnboardingSlide slide;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Hero(icon: slide.icon, extras: slide.extras),
              const SizedBox(height: 28),
              if (badge != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, height: 1.25, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                slide.text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.icon, required this.extras});

  final String icon;
  final List<String> extras;

  @override
  Widget build(BuildContext context) {
    Widget bubble(String emoji) => Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        );

    return SizedBox(
      width: 260,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle),
          ),
          Container(
            width: 140,
            height: 140,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Text(icon, style: const TextStyle(fontSize: 68)),
          ),
          if (extras.isNotEmpty) Positioned(top: 8, right: 14, child: bubble(extras[0])),
          if (extras.length > 1) Positioned(left: 0, top: 120, child: bubble(extras[1])),
          if (extras.length > 2) Positioned(bottom: 14, right: 24, child: bubble(extras[2])),
        ],
      ),
    );
  }
}
