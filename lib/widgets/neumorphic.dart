import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/soft_theme.dart';

/// Convex (extruded / raised) soft neumorphic surface.
/// Matches the exact dual-shadow softness of the reference card, buttons & pills.
class SoftSurface extends StatelessWidget {
  const SoftSurface({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.isCircle = false,
    this.elevation = 1.0,
    this.color,
    this.border,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool isCircle;
  final double elevation;
  final Color? color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final blur = (p.isDark ? 18.0 : 20.0) * elevation;
    final offset = (p.isDark ? 7.0 : 8.0) * elevation;
    final shape = isCircle ? BoxShape.circle : BoxShape.rectangle;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        shape: shape,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        border: border ??
            Border.all(
              color: p.cardBorder,
              width: p.isDark ? 0.7 : 0.9,
            ),
        boxShadow: [
          BoxShadow(
            color: p.highlight.withValues(alpha: p.isDark ? 0.42 : 0.92),
            offset: Offset(-offset, -offset),
            blurRadius: blur,
            spreadRadius: p.isDark ? -1.0 : 0.2,
          ),
          BoxShadow(
            color: p.shadow.withValues(alpha: p.isDark ? 0.88 : 0.65),
            offset: Offset(offset, offset),
            blurRadius: blur,
            spreadRadius: p.isDark ? 0.0 : -0.5,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Interactive raised neumorphic button that smoothly flattens on press.
class SoftTap extends StatefulWidget {
  const SoftTap({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 22,
    this.isCircle = false,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.elevation = 0.85,
    this.color,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool isCircle;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double elevation;
  final Color? color;
  final bool selected;

  @override
  State<SoftTap> createState() => _SoftTapState();
}

class _SoftTapState extends State<SoftTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDown = _pressed || widget.selected;
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.965 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: isDown
            ? SoftRecessed(
                width: widget.width,
                height: widget.height,
                padding: widget.padding,
                margin: widget.margin,
                borderRadius: widget.borderRadius,
                isCircle: widget.isCircle,
                depth: widget.selected ? 0.8 : 0.65,
                color: widget.color,
                child: widget.child,
              )
            : SoftSurface(
                width: widget.width,
                height: widget.height,
                padding: widget.padding,
                margin: widget.margin,
                borderRadius: widget.borderRadius,
                isCircle: widget.isCircle,
                elevation: widget.elevation,
                color: widget.color,
                child: widget.child,
              ),
      ),
    );
  }
}

/// True concave (recessed / inset shadow) soft neumorphic well.
/// Painted with an even-odd outer frame blurred strictly inside the clipped path.
class SoftRecessed extends StatelessWidget {
  const SoftRecessed({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.isCircle = false,
    this.depth = 1.0,
    this.color,
  });

  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool isCircle;
  final double depth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: CustomPaint(
        painter: _InnerShadowPainter(
          color: color ?? p.recessed,
          shadowColor: p.innerShadow.withValues(alpha: p.isDark ? 0.92 : 0.68),
          highlightColor:
              p.innerHighlight.withValues(alpha: p.isDark ? 0.34 : 0.92),
          borderRadius: borderRadius,
          isCircle: isCircle,
          depth: depth,
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}

class _InnerShadowPainter extends CustomPainter {
  const _InnerShadowPainter({
    required this.color,
    required this.shadowColor,
    required this.highlightColor,
    required this.borderRadius,
    required this.isCircle,
    required this.depth,
  });

  final Color color;
  final Color shadowColor;
  final Color highlightColor;
  final double borderRadius;
  final bool isCircle;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = isCircle
        ? math.min(size.width, size.height) / 2
        : borderRadius.clamp(0.0, math.min(size.width, size.height) / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.save();
    canvas.clipRRect(rrect);

    // Base recessed fill
    final fillPaint = Paint()..color = color;
    canvas.drawRRect(rrect, fillPaint);

    final blur = 9.0 * depth;
    final offset = 4.2 * depth;
    final spread = 16.0;
    final outerRect = rect.inflate(spread * 2);

    // Top-left dark inner shadow
    final darkPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outerRect)
      ..addRRect(rrect.shift(Offset(offset, offset)));
    canvas.drawPath(
      darkPath,
      Paint()
        ..color = shadowColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );

    // Bottom-right light inner rim highlight
    final lightPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outerRect)
      ..addRRect(rrect.shift(Offset(-offset * 0.95, -offset * 0.95)));
    canvas.drawPath(
      lightPath,
      Paint()
        ..color = highlightColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * 0.9),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InnerShadowPainter oldDelegate) =>
      color != oldDelegate.color ||
      shadowColor != oldDelegate.shadowColor ||
      highlightColor != oldDelegate.highlightColor ||
      borderRadius != oldDelegate.borderRadius ||
      isCircle != oldDelegate.isCircle ||
      depth != oldDelegate.depth;
}

/// Exact pill-shaped Light/Dark theme switch from the top-right of the video.
class SoftThemeToggle extends StatelessWidget {
  const SoftThemeToggle({
    super.key,
    required this.isDark,
    required this.onChanged,
    this.width = 58,
    this.height = 30,
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final knobSize = height - 6;
    return GestureDetector(
      onTap: () => onChanged(!isDark),
      behavior: HitTestBehavior.opaque,
      child: SoftRecessed(
        width: width,
        height: height,
        borderRadius: height / 2,
        depth: 0.72,
        color: p.surface,
        padding: const EdgeInsets.all(3),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
          child: SoftSurface(
            width: knobSize,
            height: knobSize,
            isCircle: true,
            elevation: 0.45,
            color: p.surfaceElevated,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_outlined : Icons.wb_sunny_outlined,
                  key: ValueKey(isDark),
                  size: 13.5,
                  color: p.accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Exact recessed segmented pill control (`Sign in | Join` and category tabs).
class SoftSegmentedControl extends StatelessWidget {
  const SoftSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 42,
    this.fontSize = 13,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftRecessed(
      height: height,
      borderRadius: height / 2,
      depth: 0.7,
      color: p.recessed,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                left: itemWidth * selectedIndex,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: SoftSurface(
                  borderRadius: (height - 8) / 2,
                  elevation: 0.42,
                  color: p.surfaceElevated,
                  child: const SizedBox.expand(),
                ),
              ),
              Row(
                children: List.generate(labels.length, (i) {
                  final active = i == selectedIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(i),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? p.textPrimary : p.textMuted,
                            letterSpacing: -0.15,
                          ),
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Custom sweeping arc / progress ring used in the video emblem, submit button,
/// course progress cards, and test result analytics.
class SoftArcPainter extends CustomPainter {
  const SoftArcPainter({
    required this.progress,
    required this.color,
    this.trackColor,
    this.strokeWidth = 2.6,
    this.startAngle = -math.pi / 2,
    this.sweepOverride,
    this.rotationOffset = 0.0,
  });

  final double progress;
  final Color color;
  final Color? trackColor;
  final double strokeWidth;
  final double startAngle;
  final double? sweepOverride;
  final double rotationOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (trackColor != null) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = trackColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }

    final sweep = (sweepOverride ?? (math.pi * 2 * progress.clamp(0.0, 1.0)));
    if (sweep <= 0.001) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle + rotationOffset, sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant SoftArcPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      strokeWidth != oldDelegate.strokeWidth ||
      rotationOffset != oldDelegate.rotationOffset ||
      sweepOverride != oldDelegate.sweepOverride;
}

/// Signature circular biometric / status emblem from the Instagram reel:
/// Large recessed groove enclosing a raised inner disc, sweeping coral arc,
/// and thin-stroke fingerprint morphing into a coral checkmark on completion.
class SoftEmblem extends StatelessWidget {
  const SoftEmblem({
    super.key,
    required this.progress,
    required this.isSuccess,
    this.isAnimating = false,
    this.rotation = 0.0,
    this.size = 132,
  });

  final double progress;
  final bool isSuccess;
  final bool isAnimating;
  final double rotation;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final innerSize = size * 0.59;
    final ringSize = size * 0.84;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SoftRecessed(
            width: size,
            height: size,
            isCircle: true,
            depth: 1.05,
            color: p.recessed.withValues(alpha: p.isDark ? 0.95 : 0.65),
            child: const SizedBox.expand(),
          ),
          // Coral sweeping progress arc inside the groove
          SizedBox(
            width: ringSize,
            height: ringSize,
            child: CustomPaint(
              painter: SoftArcPainter(
                progress: isSuccess ? 1.0 : progress,
                color: p.accent,
                trackColor: isSuccess
                    ? p.accent.withValues(alpha: 0.20)
                    : Colors.transparent,
                strokeWidth: isSuccess ? 2.4 : 2.3,
                startAngle: -math.pi * 0.22,
                rotationOffset: isSuccess ? 0.0 : rotation,
                sweepOverride: isSuccess
                    ? math.pi * 2
                    : (isAnimating ? math.pi * 0.52 : math.pi * 0.42),
              ),
            ),
          ),
          // Raised inner circular disc
          SoftSurface(
            width: innerSize,
            height: innerSize,
            isCircle: true,
            elevation: 0.72,
            color: p.surfaceElevated,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: isSuccess
                    ? Icon(
                        Icons.check_rounded,
                        key: const ValueKey('check'),
                        size: innerSize * 0.44,
                        color: p.accent,
                      )
                    : Icon(
                        Icons.fingerprint_rounded,
                        key: const ValueKey('finger'),
                        size: innerSize * 0.46,
                        color: p.textPrimary.withValues(alpha: 0.88),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Exact single-field recessed pill input with left icon & tiny stacked label.
class SoftPillInput extends StatelessWidget {
  const SoftPillInput({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
    this.hintText,
    this.autofocus = false,
    this.suffix,
    this.onChanged,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final String? hintText;
  final bool autofocus;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return SoftRecessed(
      height: 58,
      borderRadius: 29,
      depth: 0.78,
      color: p.surface,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Icon(
            icon,
            size: 19,
            color: p.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: p.textMuted,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 3),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: autofocus,
                  obscureText: obscureText,
                  obscuringCharacter: '●',
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  onSubmitted: onSubmitted,
                  onChanged: onChanged,
                  cursorColor: p.accent,
                  cursorWidth: 1.8,
                  cursorHeight: 17,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                    letterSpacing: obscureText ? 2.2 : -0.1,
                    height: 1.2,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: p.textMuted.withValues(alpha: 0.65),
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ?suffix,
        ],
      ),
    );
  }
}

/// Exact 3-step indicator dots beneath the auth input: active expands into a coral pill.
class SoftStepDots extends StatelessWidget {
  const SoftStepDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.onTap,
  });

  final int count;
  final int activeIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return GestureDetector(
          onTap: onTap == null ? null : () => onTap!(i),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              width: active ? 16 : 4.5,
              height: 4.5,
              decoration: BoxDecoration(
                color: active
                    ? p.accent
                    : p.textMuted.withValues(alpha: p.isDark ? 0.45 : 0.55),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Signature extruded circular action button with sweeping coral ring for loading/success.
class SoftCircleButton extends StatefulWidget {
  const SoftCircleButton({
    super.key,
    required this.onTap,
    this.icon = Icons.arrow_forward_rounded,
    this.size = 64,
    this.isLoading = false,
    this.isSuccess = false,
    this.loadingProgress = 0.0,
    this.iconColor,
  });

  final VoidCallback? onTap;
  final IconData icon;
  final double size;
  final bool isLoading;
  final bool isSuccess;
  final double loadingProgress;
  final Color? iconColor;

  @override
  State<SoftCircleButton> createState() => _SoftCircleButtonState();
}

class _SoftCircleButtonState extends State<SoftCircleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: SizedBox(
          width: widget.size + 8,
          height: widget.size + 8,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SoftSurface(
                width: widget.size,
                height: widget.size,
                isCircle: true,
                elevation: widget.isSuccess ? 0.55 : 0.85,
                color: p.surfaceElevated,
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: widget.isLoading ? 0.0 : 1.0,
                    child: Icon(
                      widget.icon,
                      size: widget.size * 0.36,
                      color: widget.isSuccess
                          ? p.accent
                          : (widget.iconColor ?? p.textPrimary),
                    ),
                  ),
                ),
              ),
              if (widget.isLoading || widget.isSuccess)
                SizedBox(
                  width: widget.size + 2,
                  height: widget.size + 2,
                  child: CustomPaint(
                    painter: SoftArcPainter(
                      progress: widget.isSuccess ? 1.0 : widget.loadingProgress,
                      color: p.accent,
                      strokeWidth: 2.3,
                      startAngle: -math.pi / 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable circular stat / course progress ring matching the video's groove aesthetic.
class SoftStatRing extends StatelessWidget {
  const SoftStatRing({
    super.key,
    required this.progress,
    required this.label,
    this.sublabel,
    this.size = 78,
    this.strokeWidth = 4.2,
    this.accentColor,
  });

  final double progress;
  final String label;
  final String? sublabel;
  final double size;
  final double strokeWidth;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final ringColor = accentColor ?? p.accent;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SoftRecessed(
            width: size,
            height: size,
            isCircle: true,
            depth: 0.72,
            color: p.recessed.withValues(alpha: 0.8),
            child: const SizedBox.expand(),
          ),
          SizedBox(
            width: size - 8,
            height: size - 8,
            child: CustomPaint(
              painter: SoftArcPainter(
                progress: progress,
                color: ringColor,
                trackColor: p.divider.withValues(alpha: 0.45),
                strokeWidth: strokeWidth,
              ),
            ),
          ),
          SoftSurface(
            width: size * 0.64,
            height: size * 0.64,
            isCircle: true,
            elevation: 0.35,
            color: p.surfaceElevated,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: size * 0.19,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                    height: 1.0,
                    letterSpacing: -0.4,
                  ),
                ),
                if (sublabel != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    sublabel!,
                    style: TextStyle(
                      fontSize: size * 0.105,
                      fontWeight: FontWeight.w600,
                      color: p.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill chip for subjects, tags, live status, or filters.
class SoftChip extends StatelessWidget {
  const SoftChip({
    super.key,
    required this.label,
    this.isActive = false,
    this.icon,
    this.accent = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
  });

  final String label;
  final bool isActive;
  final IconData? icon;
  final bool accent;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final fg = accent
        ? p.accent
        : isActive
            ? p.accent
            : p.textSecondary;

    final inner = Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: (isActive || accent) ? FontWeight.w700 : FontWeight.w600,
              color: fg,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );

    final widget = isActive
        ? SoftRecessed(
            borderRadius: 99,
            depth: 0.6,
            color: accent ? p.accentSoft : p.recessed,
            child: inner,
          )
        : SoftSurface(
            borderRadius: 99,
            elevation: 0.4,
            color: accent ? p.accentSoft : p.surfaceElevated,
            border: accent
                ? Border.all(color: p.accent.withValues(alpha: 0.25), width: 0.8)
                : null,
            child: inner,
          );

    if (onTap == null) return widget;
    return GestureDetector(onTap: onTap, child: widget);
  }
}

class SoftSectionHeader extends StatelessWidget {
  const SoftSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17.5),
          ),
        ),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: p.accent,
              ),
            ),
          ),
      ],
    );
  }
}

/// Recessed linear progress bar with smooth coral fill.
class SoftProgressBar extends StatelessWidget {
  const SoftProgressBar({
    super.key,
    required this.value,
    this.height = 7,
    this.color,
  });

  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final clamped = value.clamp(0.0, 1.0);
    return SoftRecessed(
      height: height,
      borderRadius: height / 2,
      depth: 0.5,
      color: p.recessed,
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            width: constraints.maxWidth * clamped,
            height: height,
            decoration: BoxDecoration(
              color: color ?? p.accent,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        ),
      ),
    );
  }
}
