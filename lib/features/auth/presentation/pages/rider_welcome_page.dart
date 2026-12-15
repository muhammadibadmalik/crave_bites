import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../widgets/onboarding_view.dart';

/// Screen 20: rider welcome slides.
class RiderWelcomePage extends StatelessWidget {
  const RiderWelcomePage({super.key});

  static const List<OnboardingSlide> _slides = [
    OnboardingSlide(
      icon: '🛵',
      extras: ['📦', '📍', '⏱️'],
      title: 'Deliver and earn',
      text: 'Accept nearby orders and earn on every delivery, with flexible working hours.',
    ),
    OnboardingSlide(
      icon: '🗺️',
      extras: ['📍', '🧭', '✅'],
      title: 'Smart navigation',
      text: "Follow clear steps from the restaurant to the customer's door.",
    ),
    OnboardingSlide(
      icon: '💬',
      extras: ['📞', '🔔', '💰'],
      title: 'Chat with customers',
      text: 'Message or call the customer to deliver quickly and track your earnings.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return OnboardingView(
      slides: _slides,
      badge: 'RIDER APP',
      onFinish: () => Navigator.of(context).pushNamed(AppRoutes.riderLogin),
    );
  }
}
