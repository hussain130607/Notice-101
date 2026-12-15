import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Lifts its child a few pixels and deepens the shadow while it is pressed
/// (or hovered with a mouse), then settles back. Gives every tappable surface
/// the same small, physical response.
class PressableLift extends StatefulWidget {
  const PressableLift({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.haptic = true,
    this.semanticLabel,
    this.semanticHint,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final bool haptic;
  final String? semanticLabel;
  final String? semanticHint;

  @override
  State<PressableLift> createState() => _PressableLiftState();
}

class _PressableLiftState extends State<PressableLift> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    final lifted = _pressed || _hovered;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final radius = widget.borderRadius ?? BorderRadius.circular(space.radiusLg);

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      child: MouseRegion(
        cursor: widget.onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onLongPress: widget.onLongPress,
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.haptic) HapticFeedback.selectionClick();
                  widget.onTap!();
                },
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : space.fast,
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(
              0,
              lifted ? -space.pressLift : 0,
              0,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: colors.cardShadow.withValues(
                    alpha: colors.cardShadow.a * (lifted ? 1.6 : 0.7),
                  ),
                  blurRadius: lifted ? 22 : 10,
                  offset: Offset(0, lifted ? 10 : 3),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
