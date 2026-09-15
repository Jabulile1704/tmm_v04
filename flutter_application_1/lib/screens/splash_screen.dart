import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';

/// Animated "Horizon sweep" splash: brand arcs sweep across while the
/// Mangaung logo glides up to a matching chime, then the app moves on.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _logoAsset = AssetImage('assets/images/mangaung_logo.png');

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );

  final AudioPlayer _chime = AudioPlayer();
  late final Future<void> _chimeReady = _prepareChime();

  late final Animation<double> _arc1 =
      _interval(0.00, 0.45, const Cubic(0.6, 0, 0.2, 1));
  late final Animation<double> _arc2 =
      _interval(0.07, 0.52, const Cubic(0.6, 0, 0.2, 1));
  late final Animation<double> _arc3 =
      _interval(0.12, 0.57, const Cubic(0.6, 0, 0.2, 1));
  late final Animation<double> _logo =
      _interval(0.20, 0.55, const Cubic(0.2, 0.8, 0.2, 1));
  late final Animation<double> _text = _interval(0.42, 0.62, Curves.easeOut);
  late final Animation<double> _loader =
      _interval(0.45, 0.95, Curves.easeInOut);

  Animation<double> _interval(double begin, double end, Curve curve) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: curve),
    );
  }

  @override
  void initState() {
    super.initState();
    _chimeReady; // Start loading the chime right away
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(_logoAsset, context);
  }

  @override
  void dispose() {
    _chime.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Loads the splash chime ahead of time so it starts in sync with the arcs.
  Future<void> _prepareChime() async {
    try {
      // Respects the silent switch and mixes with music already playing
      await _chime.setAudioContext(
        AudioContextConfig(respectSilence: true).build(),
      );
      await _chime.setReleaseMode(ReleaseMode.stop);
      await _chime.setSource(AssetSource('sounds/splash_chime.m4a'));
    } catch (e) {
      debugPrint('Splash chime unavailable: $e');
    }
  }

  Future<void> _playChime() async {
    try {
      await _chimeReady;
      if (!mounted) return;
      await _chime.setVolume(0.8);
      await _chime.resume();
    } catch (e) {
      debugPrint('Could not play splash chime: $e');
    }
  }

  Future<void> _start() async {
    if (!mounted) return;

    // Respect the system "reduce motion" setting
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    }

    final authProvider = context.read<AuthProvider>();
    _playChime();
    await Future.wait([
      _controller.forward(),
      _waitForAuth(authProvider),
    ]);

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    context.go(
      _nextRoute(authProvider, prefs.getBool('onboarding_complete') ?? false),
    );
  }

  /// Waits for Firebase to report the initial sign-in state, up to a limit.
  Future<void> _waitForAuth(AuthProvider authProvider) async {
    if (authProvider.authResolved) return;

    final resolved = Completer<void>();
    void listener() {
      if (authProvider.authResolved && !resolved.isCompleted) {
        resolved.complete();
      }
    }

    authProvider.addListener(listener);
    try {
      await resolved.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () {},
      );
    } finally {
      authProvider.removeListener(listener);
    }
  }

  static String _nextRoute(AuthProvider authProvider, bool onboardingComplete) {
    if (!onboardingComplete) return '/onboarding';
    if (!authProvider.isAuthenticated) return '/login';
    if (!authProvider.isEmailVerified) return '/verify-email';
    return authProvider.userType == 'job_seeker' ? '/home' : '/employer-home';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final logo = _logo.value.clamp(0.0, 1.0);
          final text = _text.value.clamp(0.0, 1.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _HorizonPainter(
                  [_arc1.value, _arc2.value, _arc3.value],
                ),
              ),
              SafeArea(
                child: Padding(
                  // Lifts the content above the arcs, as in the design
                  padding: const EdgeInsets.only(bottom: 240),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: logo,
                          child: Transform.translate(
                            offset: Offset(0, 60 * (1 - logo)),
                            child: const _LogoCard(image: _logoAsset),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Opacity(
                          opacity: text,
                          child: const Column(
                            children: [
                              Text(
                                'Tiro Mo Mangaung',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Connecting Job Seekers with Employers',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        Opacity(
                          opacity: text,
                          child: _LoaderBar(
                            progress: _loader.value.clamp(0.0, 1.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogoCard extends StatelessWidget {
  const _LogoCard({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.08),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Image(
        image: image,
        height: 108,
        fit: BoxFit.contain,
        semanticLabel: 'Mangaung logo',
      ),
    );
  }
}

class _LoaderBar extends StatelessWidget {
  const _LoaderBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// Draws the three sweeping arcs, each revealed by its own progress value.
class _HorizonPainter extends CustomPainter {
  _HorizonPainter(this.progress);

  /// How far each arc has been drawn, from 0 to 1.
  final List<double> progress;

  // Arcs from the splash design, in its 390 x 844 frame
  static const _arcs = [
    (
      start: Offset(-30, 640),
      control: Offset(195, 520),
      end: Offset(420, 600),
      width: 26.0,
      color: AppColors.lime,
    ),
    (
      start: Offset(-30, 700),
      control: Offset(195, 590),
      end: Offset(420, 668),
      width: 14.0,
      color: AppColors.primaryLight,
    ),
    (
      start: Offset(-30, 748),
      control: Offset(195, 650),
      end: Offset(420, 724),
      width: 6.0,
      color: AppColors.charcoal,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 390;
    final scaleY = size.height / 844;
    Offset scaled(Offset point) =>
        Offset(point.dx * scaleX, point.dy * scaleY);

    for (var i = 0; i < _arcs.length; i++) {
      final t = progress[i].clamp(0.0, 1.0);
      if (t == 0) continue;

      final arc = _arcs[i];
      final start = scaled(arc.start);
      final control = scaled(arc.control);
      final end = scaled(arc.end);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
      final metric = path.computeMetrics().first;

      canvas.drawPath(
        metric.extractPath(0, metric.length * t),
        Paint()
          ..color = arc.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = arc.width * scaleX
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_HorizonPainter oldDelegate) =>
      !listEquals(oldDelegate.progress, progress);
}
