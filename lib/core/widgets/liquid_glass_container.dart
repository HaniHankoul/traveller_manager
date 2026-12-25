import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Modern iPhone Liquid Glass surface with Gaussian blur, specular edge rim,
/// translucent light-blue/white sheen, and soft ambient shadow.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final double opacity;
  final bool darkTint;
  final VoidCallback? onTap;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 24,
    this.blurSigma = 22,
    this.opacity = 0.62,
    this.darkTint = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: darkTint
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.deepNavy.op(0.92),
                AppColors.royalBlue.op(0.84),
              ],
            )
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.pureWhite.op(opacity + 0.16),
                AppColors.softWhite.op(opacity),
                AppColors.iceBlue.op(opacity * 0.55),
              ],
            ),
      border: Border.all(
        color: darkTint
            ? AppColors.pureWhite.op(0.22)
            : AppColors.pureWhite.op(0.85),
        width: 1.25,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepNavy.op(darkTint ? 0.22 : 0.08),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: AppColors.skyAccent.op(darkTint ? 0.14 : 0.06),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
      ],
    );

    Widget surface = Container(
      margin: margin,
      decoration: decoration,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.pureWhite.op(darkTint ? 0.10 : 0.25),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.35],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: surface,
      );
    }
    return surface;
  }
}
