import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Frosted glass surface. [blur] is opt-in because a BackdropFilter per list
/// row is costly on low-end Android phones; list cards get the glass look from
/// a translucent fill over the already-blurred ambient background instead.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.blur = false,
    this.strong = false,
    this.borderRadius,
    this.padding,
    this.borderColor,
    this.shadow = false,
  });

  final Widget child;
  final bool blur;
  final bool strong;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final radius = borderRadius ?? BorderRadius.circular(space.radiusLg);

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            strong ? colors.glassFillStrong : colors.glassFill,
            (strong ? colors.glassFillStrong : colors.glassFill).withValues(
              alpha: (strong ? 0.75 : 0.55),
            ),
          ],
        ),
        border: Border.all(color: borderColor ?? colors.glassBorder),
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );

    if (blur) {
      content = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: space.blur, sigmaY: space.blur),
        child: content,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: colors.cardShadow,
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: ClipRRect(borderRadius: radius, child: content),
    );
  }
}

/// Soft, slowly drifting colour blobs behind the whole screen. They are blurred
/// once with [ImageFiltered], which is what makes the translucent cards read
/// as glass.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.animate = true,
  });

  final Widget child;
  final bool animate;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "reduce motion" (and keep widget tests able to settle).
    final still = !widget.animate || MediaQuery.of(context).disableAnimations;
    if (still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return ColoredBox(
      color: colors.backdrop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = reduceMotion
                    ? 0.5
                    : Curves.easeInOut.transform(_controller.value);
                return ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final w = c.maxWidth;
                      final h = c.maxHeight;
                      return Stack(
                        children: [
                          _blob(
                            colors.blobA,
                            w * 0.75,
                            Offset(-w * 0.25 + 30 * t, -h * 0.08),
                          ),
                          _blob(
                            colors.blobB,
                            w * 0.9,
                            Offset(w * 0.35 - 40 * t, h * 0.25 + 30 * t),
                          ),
                          _blob(
                            colors.blobC,
                            w * 0.6,
                            Offset(-w * 0.1 + 50 * t, h * 0.68 - 20 * t),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }

  Widget _blob(Color color, double size, Offset offset) => Positioned(
    left: offset.dx,
    top: offset.dy,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.55),
      ),
    ),
  );
}
