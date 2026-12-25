import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Animated light-blue sky gradient background featuring curved aviation routes,
/// glowing airport nodes, and subtle planes gliding along Bézier arcs.
class FlightRoutesBackground extends StatefulWidget {
  final Widget child;

  const FlightRoutesBackground({super.key, required this.child});

  @override
  State<FlightRoutesBackground> createState() => _FlightRoutesBackgroundState();
}

class _FlightRoutesBackgroundState extends State<FlightRoutesBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.skyGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft ambient sky orbs that refract beautifully through liquid glass
          Positioned(
            top: -90,
            right: -60,
            child: _AmbientOrb(size: 280, color: AppColors.skyAccent.op(0.18)),
          ),
          Positioned(
            bottom: 110,
            left: -80,
            child: _AmbientOrb(size: 250, color: AppColors.cobalt.op(0.12)),
          ),
          Positioned(
            top: 260,
            right: -50,
            child: _AmbientOrb(size: 200, color: AppColors.pureWhite.op(0.65)),
          ),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _FlightRoutesPainter(progress: _controller.value),
                  size: Size.infinite,
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.op(0.0)]),
      ),
    );
  }
}

class _RouteDef {
  final Offset start;
  final Offset control;
  final Offset end;
  final double phaseOffset;

  const _RouteDef(this.start, this.control, this.end, this.phaseOffset);
}

class _FlightRoutesPainter extends CustomPainter {
  final double progress;

  _FlightRoutesPainter({required this.progress});

  static const List<_RouteDef> _routes = [
    _RouteDef(Offset(0.06, 0.16), Offset(0.45, 0.03), Offset(0.92, 0.22), 0.0),
    _RouteDef(Offset(0.94, 0.42), Offset(0.50, 0.28), Offset(0.08, 0.56), 0.34),
    _RouteDef(Offset(0.10, 0.80), Offset(0.55, 0.62), Offset(0.90, 0.76), 0.66),
    _RouteDef(Offset(0.24, 0.08), Offset(0.72, 0.36), Offset(0.64, 0.90), 0.50),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final routePaint = Paint()
      ..color = AppColors.cobalt.op(0.16)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final nodeOuterPaint = Paint()
      ..color = AppColors.skyAccent.op(0.22)
      ..style = PaintingStyle.fill;

    final nodeInnerPaint = Paint()
      ..color = AppColors.deepNavy.op(0.35)
      ..style = PaintingStyle.fill;

    for (final route in _routes) {
      final p0 = Offset(
        route.start.dx * size.width,
        route.start.dy * size.height,
      );
      final p1 = Offset(
        route.control.dx * size.width,
        route.control.dy * size.height,
      );
      final p2 = Offset(route.end.dx * size.width, route.end.dy * size.height);

      // Draw dashed quadratic Bézier curve
      _drawDashedQuadBezier(canvas, p0, p1, p2, routePaint);

      // Draw airport hub nodes
      for (final endpoint in [p0, p2]) {
        canvas.drawCircle(endpoint, 5.5, nodeOuterPaint);
        canvas.drawCircle(endpoint, 2.4, nodeInnerPaint);
      }

      // Compute animated plane position & tangent angle
      final t = (progress + route.phaseOffset) % 1.0;
      final pos = _quadPoint(p0, p1, p2, t);
      final tangent = _quadTangent(p0, p1, p2, t);
      final angle = math.atan2(tangent.dy, tangent.dx);

      // Draw subtle contrail behind the plane
      final trailStart = _quadPoint(p0, p1, p2, math.max(0.0, t - 0.08));
      final trailPaint = Paint()
        ..shader = LinearGradient(
          colors: [AppColors.skyAccent.op(0.0), AppColors.cobalt.op(0.32)],
        ).createShader(Rect.fromPoints(trailStart, pos))
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(trailStart, pos, trailPaint);

      _drawPlane(canvas, pos, angle);
    }
  }

  void _drawDashedQuadBezier(
    Canvas canvas,
    Offset p0,
    Offset p1,
    Offset p2,
    Paint paint,
  ) {
    const segments = 46;
    for (int i = 0; i < segments; i += 2) {
      final t1 = i / segments;
      final t2 = math.min(1.0, (i + 1.15) / segments);
      final a = _quadPoint(p0, p1, p2, t1);
      final b = _quadPoint(p0, p1, p2, t2);
      canvas.drawLine(a, b, paint);
    }
  }

  Offset _quadPoint(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  Offset _quadTangent(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return Offset(
      2 * u * (p1.dx - p0.dx) + 2 * t * (p2.dx - p1.dx),
      2 * u * (p1.dy - p0.dy) + 2 * t * (p2.dy - p1.dy),
    );
  }

  void _drawPlane(Canvas canvas, Offset position, double angle) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    final planePaint = Paint()
      ..color = AppColors.deepNavy.op(0.45)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(9, 0) // nose
      ..lineTo(1, -2.2)
      ..lineTo(-2.5, -8.5) // top wing
      ..lineTo(-4.8, -8.5)
      ..lineTo(-2.6, -2.0)
      ..lineTo(-7.2, -1.6)
      ..lineTo(-9.0, -4.2) // tail fin
      ..lineTo(-10.2, -4.2)
      ..lineTo(-8.8, 0)
      ..lineTo(-10.2, 4.2)
      ..lineTo(-9.0, 4.2)
      ..lineTo(-7.2, 1.6)
      ..lineTo(-2.6, 2.0)
      ..lineTo(-4.8, 8.5) // bottom wing
      ..lineTo(-2.5, 8.5)
      ..lineTo(1, 2.2)
      ..close();

    canvas.drawPath(path, planePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FlightRoutesPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
