import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../widgets/onboarding_view.dart';

/// Screen 2: customer onboarding (3 slides).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  static const List<OnboardingSlide> _slides = [
    OnboardingSlide(
      icon: '🍔',
      extras: ['🍕', '🥤', '🍟'],
      title: 'All your favourite foods',
      text: 'Order from your favourite menu with easy, on-demand delivery.',
    ),
    OnboardingSlide(
      icon: '🛵',
      extras: ['📦', '📍', '⏱️'],
      title: 'Fast delivery to your doorstep',
      text: 'Your order is prepared fresh and delivered quickly by our rider.',
    ),
    OnboardingSlide(
      icon: '💬',
      extras: ['🗺️', '✅', '🔔'],
      title: 'Track and chat in real time',
      text: 'Follow your order step by step and message your rider.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return OnboardingView(
      slides: _slides,
      onFinish: () => Navigator.of(context).pushReplacementNamed(AppRoutes.role),
    );
  }
}
