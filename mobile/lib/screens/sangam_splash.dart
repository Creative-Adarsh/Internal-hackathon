import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../localization/app_localizations.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'dashboards.dart';

// Rebrand-friendly color tokens for this screen.
const Color sangamBackgroundTop = Color(0xFFFFFCF5);
const Color sangamBackgroundBottom = Color(0xFFFFE4EC);
const Color sangamBaseTextColor = Color(0xFF372735);
const Color sangamAccentStart = Color(0xFFE74C72);
const Color sangamAccentEnd = Color(0xFF8D3D8F);
const Color sangamHeartColor = Color(0xFFF04468);
const Color sangamHeartShadowColor = Color(0x4DF04468);

// Change these names to quickly try a different Google Fonts pairing.
const String sangamBaseFontFamily = 'Poppins';
const String sangamAccentFontFamily = 'Great Vibes';

const Duration sangamSplashDuration = Duration(milliseconds: 2900);

/// First screen shown by the app.
///
/// The wordmark enters first. The heart then emerges from the decorative "m"
/// and follows a soft upward/outward path before this route is replaced.
class SangamSplashScreen extends StatefulWidget {
  const SangamSplashScreen({super.key, this.nextScreen = const HomeScreen()});

  final Widget nextScreen;

  @override
  State<SangamSplashScreen> createState() => _SangamSplashScreenState();
}

class _SangamSplashScreenState extends State<SangamSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wordmarkFade;
  late final Animation<double> _wordmarkScale;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _heartProgress;
  late final Animation<double> _heartOpacity;
  late Future<bool> _authCheckFuture;

  @override
  void initState() {
    super.initState();
    _authCheckFuture = context.read<AuthService>().checkAuthStatus();
    _controller = AnimationController(
      vsync: this,
      duration: sangamSplashDuration,
    );

    // Entrance: a soft fade, slight scale-up, and short upward slide.
    final wordmarkCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.34, curve: Curves.easeOutCubic),
    );
    _wordmarkFade = Tween<double>(begin: 0, end: 1).animate(wordmarkCurve);
    _wordmarkScale = Tween<double>(begin: 0.88, end: 1).animate(wordmarkCurve);
    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(wordmarkCurve);

    // Heart motion begins after the wordmark has mostly settled.
    _heartProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.88, curve: Curves.easeInOutCubic),
    );
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 22),
      TweenSequenceItem(tween: ConstantTween(1), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 28),
    ]).animate(_heartProgress);

    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) async {
    if (status != AnimationStatus.completed || !mounted) return;
    
    final isLoggedIn = await _authCheckFuture;
    if (!mounted) return;
    final authService = context.read<AuthService>();
    Widget targetScreen = widget.nextScreen;
    
    if (isLoggedIn) {
      final role = authService.currentUserRole;
      if (role == 'individual') {
        targetScreen = const IndividualDashboard();
      } else if (role == 'family_head') {
        targetScreen = const FamilyDashboard();
      } else if (role == 'lost_found' || role == 'admin') {
        targetScreen = const StaffDashboard();
      }
    }

    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => targetScreen));
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sangamBackgroundTop, sangamBackgroundBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final baseSize = (constraints.maxWidth * 0.145)
                    .clamp(42.0, 68.0)
                    .toDouble();
                return FadeTransition(
                  opacity: _wordmarkFade,
                  child: SlideTransition(
                    position: _wordmarkSlide,
                    child: ScaleTransition(
                      scale: _wordmarkScale,
                      child: _SangamWordmark(
                        baseFontSize: baseSize,
                        heartProgress: _heartProgress,
                        heartOpacity: _heartOpacity,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SangamWordmark extends StatelessWidget {
  const _SangamWordmark({
    required this.baseFontSize,
    required this.heartProgress,
    required this.heartOpacity,
  });

  final double baseFontSize;
  final Animation<double> heartProgress;
  final Animation<double> heartOpacity;

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.getFont(
      sangamBaseFontFamily,
      color: sangamBaseTextColor,
      fontSize: baseFontSize,
      fontWeight: FontWeight.w500,
      height: 1,
      letterSpacing: -1.4,
    );
    final accentSize = baseFontSize * 1.28;

    return Semantics(
      label: 'Sangam',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('S', style: baseStyle.copyWith(fontWeight: FontWeight.w700)),
            Text('anga', style: baseStyle),
            Transform.translate(
              offset: Offset(-baseFontSize * 0.035, baseFontSize * 0.035),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                      colors: [sangamAccentStart, sangamAccentEnd],
                    ).createShader(bounds),
                    child: Text(
                      'm',
                      style: GoogleFonts.getFont(
                        sangamAccentFontFamily,
                        color: Colors.white,
                        fontSize: accentSize,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -baseFontSize * 0.08,
                    right: -baseFontSize * 0.03,
                    child: _FloatingHeart(
                      size: baseFontSize * 0.29,
                      progress: heartProgress,
                      opacity: heartOpacity,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingHeart extends StatelessWidget {
  const _FloatingHeart({
    required this.size,
    required this.progress,
    required this.opacity,
  });

  final double size;
  final Animation<double> progress;
  final Animation<double> opacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final t = progress.value;

        // A small sine wave makes the diagonal rise feel organic rather than
        // like a straight mechanical translation.
        final driftX =
            size * (0.15 + (2.0 * t)) + math.sin(t * math.pi * 2) * size * 0.28;
        final riseY = -size * (0.15 + (3.15 * t));
        final pulse = math.sin(t * math.pi * 4) * 0.045;
        final scale = 0.62 + (0.48 * t) + pulse;

        return Opacity(
          opacity: opacity.value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(driftX, riseY),
            child: Transform.rotate(
              angle: math.sin(t * math.pi * 2) * 0.08,
              child: Transform.scale(scale: scale, child: child),
            ),
          ),
        );
      },
      child: Icon(
        Icons.favorite_rounded,
        size: size,
        color: sangamHeartColor,
        shadows: const [Shadow(color: sangamHeartShadowColor, blurRadius: 10)],
      ),
    );
  }
}

/// Compatibility destination for callers that do not supply a next screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          context.l10n.tr('navHome'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
