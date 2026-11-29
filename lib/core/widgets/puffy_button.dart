import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';

/// The "puffy" 3D button from the design: a solid lip under the button
/// that disappears when pressed, so the button sinks by [_lipHeight].
class PuffyButton extends StatefulWidget {
  const PuffyButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color = AppColors.tiffanyBlue,
    this.lipColor = AppColors.tiffanyBlueShadow,
    this.circleSize,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.xxl,
      vertical: AppSpacing.m,
    ),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color color;
  final Color lipColor;

  /// Makes the button a circle of this size (e.g. the "+" button).
  /// Without it the button is a pill that fits its child.
  final double? circleSize;

  /// Inner padding of a pill button; ignored for circles.
  final EdgeInsets padding;

  @override
  State<PuffyButton> createState() => _PuffyButtonState();
}

class _PuffyButtonState extends State<PuffyButton> {
  static const double _lipHeight = 4;

  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final circleSize = widget.circleSize;
    final lip = _pressed ? 0.0 : _lipHeight;

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: widget.onPressed == null ? 0.45 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: circleSize,
            height: circleSize,
            // Reserves space for the lip so the layout never changes;
            // the press is drawn with transform only.
            margin: const EdgeInsets.only(bottom: _lipHeight),
            transform: Matrix4.translationValues(0, _lipHeight - lip, 0),
            padding: circleSize == null ? widget.padding : null,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.color,
              shape: circleSize == null ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: circleSize == null
                  ? BorderRadius.circular(AppRadii.button)
                  : null,
              boxShadow: [
                BoxShadow(color: widget.lipColor, offset: Offset(0, lip)),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
