import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:async';
import '../main.dart'; // To access AuthGate

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class FluidElasticCurve extends Curve {
  const FluidElasticCurve();
  @override
  double transformInternal(double t) {
    if (t == 0.0 || t == 1.0) return t;
    final double p = 0.5; // Softer period
    return math.pow(2.0, -9.0 * t) * math.sin((t - p / 4.0) * (math.pi * 2.0) / p) + 1.0;
  }
}

class ParticleConfig {
  final double x0, y0, ampX, ampY, loopSpeedX, loopSpeedY, phaseX, phaseY, radius;
  final Color color;

  ParticleConfig({
    required this.x0,
    required this.y0,
    required this.ampX,
    required this.ampY,
    required this.loopSpeedX,
    required this.loopSpeedY,
    required this.phaseX,
    required this.phaseY,
    required this.color,
    required this.radius,
  });
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;
  late final AnimationController _exitController;
  late final AnimationController _particleController;

  late final Animation<double> _entranceAnim;
  late final Animation<double> _opacity;
  late final Animation<double> _blur;

  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseY;

  late final Animation<double> _exitScale;
  late final Animation<double> _exitOpacity;

  List<ParticleConfig>? _particleConfigs;
  double _maxDistance = 100.0;

  @override
  void initState() {
    super.initState();
    // A long duration allows the particles to gently drift over 30 seconds
    _particleController = AnimationController(
        vsync: this, duration: const Duration(seconds: 30))..repeat();

    _mainController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
    _exitController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _entranceAnim = CurvedAnimation(
      parent: _mainController,
      curve: const FluidElasticCurve(),
    );

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _mainController, curve: const Interval(0.0, 0.4, curve: Curves.easeIn)),
    );

    _blur = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(parent: _mainController, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)),
    );

    _pulseScale = Tween(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
    _pulseY = Tween(begin: 0.0, end: -10.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );

    _exitScale = Tween(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );
    _exitOpacity = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeOutCubic),
    );

    _mainController.forward().then((_) {
      _pulseController.repeat(reverse: true);
    });

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _exitController.forward().then((_) {
          Navigator.of(context).pushReplacement(
            FadeRevealPageRoute(page: const AuthGate()),
          );
        });
      }
    });
  }

  void _initParticles(Size size) {
    if (_particleConfigs != null) return;
    
    final rnd = math.Random(1337);
    final particleCount = size.width > 400 ? 55 : 40;
    _maxDistance = size.width > 400 ? 130.0 : 100.0;
    
    _particleConfigs = List.generate(particleCount, (i) {
      return ParticleConfig(
        x0: (rnd.nextDouble() * 1.5 - 0.25) * size.width,
        y0: (rnd.nextDouble() * 1.5 - 0.25) * size.height,
        ampX: (rnd.nextDouble() * 0.5 + 0.5) * 100.0,
        ampY: (rnd.nextDouble() * 0.5 + 0.5) * 100.0,
        loopSpeedX: (rnd.nextInt(2) + 1) * math.pi * 2,
        loopSpeedY: (rnd.nextInt(2) + 1) * math.pi * 2,
        phaseX: rnd.nextDouble() * math.pi * 2,
        phaseY: rnd.nextDouble() * math.pi * 2,
        color: rnd.nextBool() ? const Color(0xFFB3E5FC) : const Color(0xFFF8BBD0),
        radius: rnd.nextDouble() * 1.5 + 1.2,
      );
    });
  }

  @override
  void dispose() {
    _particleController.dispose();
    _mainController.dispose();
    _pulseController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = constraints.maxHeight;
          final screenWidth = constraints.maxWidth;
          
          if (screenWidth > 0 && screenHeight > 0) {
             _initParticles(Size(screenWidth, screenHeight));
          }
          
          return AnimatedBuilder(
            animation: Listenable.merge([
              _mainController, 
              _pulseController, 
              _exitController,
              _particleController
            ]),
            builder: (context, child) {
              final logoYOffset = (1.0 - _entranceAnim.value) * -screenHeight * 0.5;
              final textYOffset = (1.0 - _entranceAnim.value) * screenHeight * 0.5;

              final floatY = _mainController.isCompleted ? _pulseY.value : 0.0;
              final floatScale = _mainController.isCompleted ? _pulseScale.value : 1.0;

              final currentOpacity = (_opacity.value * _exitOpacity.value).clamp(0.0, 1.0);
              final currentScale = floatScale * _exitScale.value;

              return Stack(
                fit: StackFit.expand,
                children: [
                  if (_particleConfigs != null)
                    CustomPaint(
                      painter: ParticleNetworkPainter(
                        time: _particleController.value, 
                        configs: _particleConfigs!, 
                        maxDistance: _maxDistance
                      ),
                    ),

                  if (_blur.value > 0.0)
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: _blur.value,
                          sigmaY: _blur.value,
                        ),
                        child: Container(
                          color: Colors.transparent,
                        ),
                      ),
                    ),

                  Center(
                    child: Opacity(
                      opacity: currentOpacity,
                      child: Transform.scale(
                        scale: currentScale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.translate(
                              offset: Offset(0.0, logoYOffset + floatY),
                              child: Hero(
                                tag: 'app_logo',
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  width: 250,
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Transform.translate(
                              offset: Offset(0.0, textYOffset + floatY * 0.5),
                              child: Image.asset(
                                'assets/images/manaa_wordmark.png',
                                width: 300,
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
          );
        }
      ),
    );
  }
}

class ParticleNetworkPainter extends CustomPainter {
  final double time;
  final List<ParticleConfig> configs;
  final double maxDistance;

  ParticleNetworkPainter({
      required this.time, 
      required this.configs, 
      required this.maxDistance
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width == 0 || size.height == 0) return;

    List<Offset> positions = List.generate(configs.length, (i) {
      final c = configs[i];
      // Modulate wandering loop
      double cx = c.x0 + math.sin(time * c.loopSpeedX + c.phaseX) * c.ampX;
      double cy = c.y0 + math.cos(time * c.loopSpeedY + c.phaseY) * c.ampY;
      return Offset(cx, cy);
    });
    
    // Draw interconnecting thin lines
    for (int i = 0; i < configs.length; i++) {
        for (int j = i + 1; j < configs.length; j++) {
            double dx = positions[i].dx - positions[j].dx;
            double dy = positions[i].dy - positions[j].dy;
            double distSq = dx * dx + dy * dy;
            
            if (distSq < maxDistance * maxDistance) {
              double dist = math.sqrt(distSq);
              // Fade curve prevents stark appearing/disappearing lines
              double opacity = math.pow((1.0 - (dist / maxDistance)), 1.5).toDouble();
              
              Color mixedColor = Color.lerp(configs[i].color, configs[j].color, 0.5)!;
              
              final linePaint = Paint()
                ..color = mixedColor.withValues(alpha: opacity * 0.4)
                ..strokeWidth = 1.0;
                
              canvas.drawLine(positions[i], positions[j], linePaint);
            }
        }
    }
    
    // Draw the nodes
    for (int i = 0; i < configs.length; i++) {
      final dotPaint = Paint()..color = configs[i].color.withValues(alpha: 0.85);
      canvas.drawCircle(positions[i], configs[i].radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticleNetworkPainter oldDelegate) {
    return oldDelegate.time != time;
  }
}

class FadeRevealPageRoute extends PageRouteBuilder {
  final Widget page;

  FadeRevealPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        );
}
