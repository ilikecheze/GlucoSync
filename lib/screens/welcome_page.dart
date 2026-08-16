import 'package:flutter/material.dart';

import 'home_page.dart';
import 'preferences_onboarding_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static const routeName = '/welcome';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final args = ModalRoute.of(context)?.settings.arguments;
    final continueToPreferences =
        args is Map && args['continueToPreferences'] == true;

    return Scaffold(
      backgroundColor: const Color(0xFF0D2741),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF5EB5C5).withValues(alpha: 0.60),
                    const Color(0xFF355C7C),
                    const Color(0xFF2B3F5E),
                  ],
                  stops: const [0.0, 0.62, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        _LogoMark(
                          size: (size.width * 0.18).clamp(56, 90),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Welcome to\nGlucoSync',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                height: 1.05,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _GlassPanel(
                          child: Text(
                            'GlucoSync harnesses the science of  '
                            'music\ntempo entrainment — aligning your\n'
                            "body's natural rhythms with carefully\n"
                            'curated soundscapes to reduce blood\n'
                            'pressure, stabilize blood glucose levels,\n'
                            'and guide your nervous system toward a\n'
                            'calmer, healthier state.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  height: 1.35,
                                ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _FeatureCard(
                          icon: Icons.favorite_border,
                          title: 'Real-Time Heart Rate',
                          description:
                              'Continuously monitors your heart rate\n'
                              'via Apple Watch, delivering precise\n'
                              'biometric feedback every second.',
                        ),
                        const SizedBox(height: 12),
                        const _FeatureCard(
                          icon: Icons.graphic_eq,
                          title: 'AI Playlist Generation',
                          description:
                              'Our intelligent algorithm curates music\n'
                              'with scientifically-calibrated tempos\n'
                              'designed to guide your heart rate\n'
                              'toward its target.',
                        ),
                        const SizedBox(height: 12),
                        const _FeatureCard(
                          icon: Icons.psychology_outlined,
                          title: 'Parasympathetic Activation',
                          description:
                              "Specially selected rhythms stimulate\n"
                              "your nervous system's rest-and-digest\n"
                              'response, naturally reducing stress,\n'
                              'blood pressure, and glucose levels.',
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF5D748C).withValues(alpha: 0.70),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(
                          continueToPreferences
                              ? PreferencesOnboardingPage.routeName
                              : HomePage.routeName,
                        );
                      },
                      child: const Text('Get Started'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        color: Colors.white.withValues(alpha: 0.10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(
        Icons.monitor_heart_outlined,
        color: Colors.white.withValues(alpha: 0.92),
        size: size * 0.48,
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: child,
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Icon(icon, color: Colors.white.withValues(alpha: 0.90), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

