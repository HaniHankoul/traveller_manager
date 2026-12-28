import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Optimized animated aviation background.
///
/// Static elements:
/// - Dashed Bézier routes.
/// - Airport hub nodes.
///
/// Cached animated assets:
/// - Airplane vector drawing.
///
/// Animated elements:
/// - Airplane positions and rotations.
/// - Contrails.
///
/// Performance:
/// - Approximately 30 FPS animation updates.
/// - Pauses when the application is inactive.
/// - No repeated airplane Path construction.
/// - No repeated static route calculations.
class FlightRoutesBackground extends StatefulWidget {
  final Widget child;

  const FlightRoutesBackground({super.key, required this.child});

  @override
  State<FlightRoutesBackground> createState() => _FlightRoutesBackgroundState();
}

class _FlightRoutesBackgroundState extends State<FlightRoutesBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  late final ValueNotifier<double> _progress;
  late final _FlightRoutesPainter _painter;

  Duration? _lastPublishedFrame;

  static const Duration _frameInterval = Duration(milliseconds: 33);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _progress = ValueNotifier(0.0);

    _painter = _FlightRoutesPainter(progress: _progress);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    );

    _controller.addListener(_onAnimationTick);

    _controller.repeat();
  }

  /// Publish animation updates approximately 30 times per second.
  void _onAnimationTick() {
    final elapsed = _controller.lastElapsedDuration;

    if (elapsed == null) return;

    if (_lastPublishedFrame == null ||
        elapsed - _lastPublishedFrame! >= _frameInterval) {
      _lastPublishedFrame = elapsed;
      _progress.value = _controller.value;
    }
  }

  /// Pause animation when the application is not visible.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _lastPublishedFrame = null;
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _controller.removeListener(_onAnimationTick);
    _controller.dispose();

    _progress.dispose();

    _painter.disposeCache();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.skyGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient sky orbs.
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

          // Isolate animated painting from the rest of the widget tree.
          RepaintBoundary(
            child: CustomPaint(painter: _painter, size: Size.infinite),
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
  final ValueNotifier<double> progress;

  ui.Picture? _cachedRoutes;
  ui.Picture? _cachedPlane;

  Size? _cachedSize;

  _FlightRoutesPainter({required this.progress}) : super(repaint: progress);

  // Original route definitions.
  static const List<_RouteDef> _routes = [
    _RouteDef(Offset(0.06, 0.16), Offset(0.45, 0.03), Offset(0.92, 0.22), 0.0),
    _RouteDef(Offset(0.94, 0.42), Offset(0.50, 0.28), Offset(0.08, 0.56), 0.34),
    _RouteDef(Offset(0.10, 0.80), Offset(0.55, 0.62), Offset(0.90, 0.76), 0.66),
    _RouteDef(Offset(0.24, 0.08), Offset(0.72, 0.36), Offset(0.64, 0.90), 0.50),
  ];

  // Reusable paints.
  static final Paint _routePaint = Paint()
    ..color = AppColors.cobalt.op(0.16)
    ..strokeWidth = 1.3
    ..style = PaintingStyle.stroke;

  static final Paint _nodeOuterPaint = Paint()
    ..color = AppColors.skyAccent.op(0.22)
    ..style = PaintingStyle.fill;

  static final Paint _nodeInnerPaint = Paint()
    ..color = AppColors.deepNavy.op(0.35)
    ..style = PaintingStyle.fill;

  static final Paint _planePaint = Paint()
    ..color = AppColors.deepNavy.op(0.45)
    ..style = PaintingStyle.fill;

  // Reusable trail gradient.
  static final LinearGradient _trailGradient = LinearGradient(
    colors: [AppColors.skyAccent.op(0.0), AppColors.cobalt.op(0.32)],
  );

  // Reusable trail paint.
  final Paint _trailPaint = Paint()
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  // Original airplane geometry.
  //
  // Constructed only once and reused to create a cached Picture.
  static final Path _planePath = Path()
    ..moveTo(9, 0)
    ..lineTo(1, -2.2)
    ..lineTo(-2.5, -8.5)
    ..lineTo(-4.8, -8.5)
    ..lineTo(-2.6, -2.0)
    ..lineTo(-7.2, -1.6)
    ..lineTo(-9.0, -4.2)
    ..lineTo(-10.2, -4.2)
    ..lineTo(-8.8, 0)
    ..lineTo(-10.2, 4.2)
    ..lineTo(-9.0, 4.2)
    ..lineTo(-7.2, 1.6)
    ..lineTo(-2.6, 2.0)
    ..lineTo(-4.8, 8.5)
    ..lineTo(-2.5, 8.5)
    ..lineTo(1, 2.2)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    // Draw cached static routes.
    _drawCachedRoutes(canvas, size);

    // Draw animated airplanes and contrails.
    for (final route in _routes) {
      final p0 = _scale(route.start, size);
      final p1 = _scale(route.control, size);
      final p2 = _scale(route.end, size);

      final t = (progress.value + route.phaseOffset) % 1.0;

      final position = _quadPoint(p0, p1, p2, t);

      final tangent = _quadTangent(p0, p1, p2, t);

      final angle = math.atan2(tangent.dy, tangent.dx);

      // Contrail position.
      final trailStart = _quadPoint(p0, p1, p2, math.max(0.0, t - 0.08));

      // Update reusable gradient paint.
      _trailPaint.shader = _trailGradient.createShader(
        Rect.fromPoints(trailStart, position),
      );

      canvas.drawLine(trailStart, position, _trailPaint);

      // Draw cached airplane.
      _drawPlane(canvas, position, angle);
    }
  }

  // ----------------------------------------------------------
  // STATIC ROUTE CACHING
  // ----------------------------------------------------------

  void _drawCachedRoutes(Canvas canvas, Size size) {
    if (_cachedRoutes == null || _cachedSize != size) {
      _cachedRoutes?.dispose();

      final recorder = ui.PictureRecorder();
      final recordingCanvas = Canvas(recorder);

      _drawStaticRoutes(recordingCanvas, size);

      _cachedRoutes = recorder.endRecording();
      _cachedSize = size;
    }

    canvas.drawPicture(_cachedRoutes!);
  }

  /// Draw routes and airport nodes only when the cache is created.
  void _drawStaticRoutes(Canvas canvas, Size size) {
    for (final route in _routes) {
      final p0 = _scale(route.start, size);
      final p1 = _scale(route.control, size);
      final p2 = _scale(route.end, size);

      // Dashed Bézier route.
      _drawDashedQuadBezier(canvas, p0, p1, p2);

      // Airport nodes.
      canvas.drawCircle(p0, 5.5, _nodeOuterPaint);

      canvas.drawCircle(p0, 2.4, _nodeInnerPaint);

      canvas.drawCircle(p2, 5.5, _nodeOuterPaint);

      canvas.drawCircle(p2, 2.4, _nodeInnerPaint);
    }
  }

  // ----------------------------------------------------------
  // PLANE PICTURE CACHING
  // ----------------------------------------------------------

  ui.Picture _getPlanePicture() {
    return _cachedPlane ??= (() {
      final recorder = ui.PictureRecorder();

      final recordingCanvas = Canvas(
        recorder,
        const Rect.fromLTWH(-12, -12, 24, 24),
      );

      recordingCanvas.drawPath(_planePath, _planePaint);

      return recorder.endRecording();
    })();
  }

  void _drawPlane(Canvas canvas, Offset position, double angle) {
    canvas.save();

    canvas.translate(position.dx, position.dy);

    canvas.rotate(angle);

    // Reuse the recorded vector drawing instead of rebuilding
    // and redrawing the original airplane Path.
    canvas.drawPicture(_getPlanePicture());

    canvas.restore();
  }

  // ----------------------------------------------------------
  // BÉZIER MATHEMATICS
  // ----------------------------------------------------------

  Offset _scale(Offset point, Size size) {
    return Offset(point.dx * size.width, point.dy * size.height);
  }

  void _drawDashedQuadBezier(Canvas canvas, Offset p0, Offset p1, Offset p2) {
    const segments = 46;

    for (int i = 0; i < segments; i += 2) {
      final t1 = i / segments;

      final t2 = math.min(1.0, (i + 1.15) / segments);

      final a = _quadPoint(p0, p1, p2, t1);

      final b = _quadPoint(p0, p1, p2, t2);

      canvas.drawLine(a, b, _routePaint);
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

  // ----------------------------------------------------------
  // RESOURCE MANAGEMENT
  // ----------------------------------------------------------

  void disposeCache() {
    _cachedRoutes?.dispose();
    _cachedRoutes = null;

    _cachedPlane?.dispose();
    _cachedPlane = null;

    _cachedSize = null;
  }

  @override
  bool shouldRepaint(covariant _FlightRoutesPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
