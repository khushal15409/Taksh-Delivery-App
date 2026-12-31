import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import 'splash_controller.dart';

/// Loading screen: the layout and animation of the Taksh customer app's splash,
/// with this app's own blue theme, name, wording and delivery artwork.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.surface, Colors.white, Color(0xFFE3F0FD)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          children: [
            // Soft brand-colour glows in the corners.
            const Positioned(
                top: -90,
                right: -70,
                child: _Glow(size: 260, color: Color(0x331565C0))),
            const Positioned(
                bottom: -110,
                left: -80,
                child: _Glow(size: 300, color: Color(0x3342A5F5))),
            SafeArea(
              // Very large phone fonts would not fit on small screens.
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      _FadeSlideIn(
                        offset: -16,
                        duration: const Duration(milliseconds: 700),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 40),
                          padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: const Color(0xFFDCE7F5)),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x1F1565C0),
                                  blurRadius: 40,
                                  offset: Offset(0, 16)),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/images/taksh_logo_mark.png',
                                filterQuality: FilterQuality.high,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                AppStrings.appName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.brandBlue,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Manage deliveries, track orders and grow with Taksh',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const _FadeSlideIn(
                        delay: Duration(milliseconds: 300),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Offer(
                                icon: Icons.inventory_2_rounded,
                                label: 'Pickup',
                                color: AppColors.primary),
                            _Offer(
                                icon: Icons.local_shipping_rounded,
                                label: 'Delivery',
                                color: AppTheme.brandBlue),
                            _Offer(
                                icon: Icons.assignment_return_rounded,
                                label: 'Returns',
                                color: AppTheme.deepBlue),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Delivery truck on its route.
                      Flexible(
                        flex: 6,
                        child: _FadeSlideIn(
                          delay: const Duration(milliseconds: 420),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                'assets/images/splash_art.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      const _FadeSlideIn(
                        delay: Duration(milliseconds: 500),
                        child: _LoadingBar(),
                      ),
                      const SizedBox(height: 40),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

/// A blurred round glow of a brand colour.
class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
      ),
    );
  }
}

/// "Pickup", "Delivery", "Returns" pill under the logo.
class _Offer extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Offer({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFDCE7F5)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
                color: color.withAlpha(28), shape: BoxShape.circle),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 7),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                  height: 1.15)),
        ],
      ),
    );
  }
}

/// Rounded blue progress bar with a small caption.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              minHeight: 6,
              color: AppTheme.brandBlue,
              backgroundColor: Color(0xFFD6E8FB),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('Getting things ready…',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.muted)),
      ],
    );
  }
}

/// One-shot entrance animation (fade + slide up) for cards and sections.
class _FadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  const _FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offset = 24,
  });

  @override
  Widget build(BuildContext context) {
    final total = duration + delay;
    final startFraction = total.inMilliseconds == 0
        ? 0.0
        : delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(startFraction, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - v) * offset),
          child: child,
        ),
      ),
    );
  }
}
