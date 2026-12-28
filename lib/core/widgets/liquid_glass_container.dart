import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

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
    Widget surface = AnimatedScale(
      scale: onTap != null ? 0.98 : 1.0,
      duration: Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: GlassContainer(
        useOwnLayer: true,
        platformViewBackdrop: false,
        settings: LiquidGlassSettings(shadowElevation: 2),
        allowElevation: true,
        margin: margin,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: surface);
    }
    return surface;
  }
}
