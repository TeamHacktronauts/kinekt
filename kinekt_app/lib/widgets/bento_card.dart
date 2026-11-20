import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';

/// Leap Fitness Athletic Card with subtle sports glow, rounded squircles,
/// and responsive touch elevation.
class BentoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;
  final bool isGlow;

  const BentoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderRadius = 18.0,
    this.boxShadow,
    this.isGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor ??
        (isGlow
            ? KinektTheme.leapFlame.withValues(alpha: 0.6)
            : KinektTheme.darkBorder);

    final effectiveBoxShadow = boxShadow ??
        (isGlow
            ? [
                BoxShadow(
                  color: KinektTheme.leapFlame.withValues(alpha: 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ]);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: KinektTheme.leapFlame.withValues(alpha: 0.12),
        highlightColor: KinektTheme.leapCyan.withValues(alpha: 0.05),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: gradient == null ? (backgroundColor ?? KinektTheme.darkSurface) : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: effectiveBorderColor,
              width: isGlow ? 1.5 : 1.2,
            ),
            boxShadow: effectiveBoxShadow,
          ),
          child: child,
        ),
      ),
    );
  }
}
