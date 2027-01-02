import 'package:material_ui/material_ui.dart';

/// Global reusable rounded/scenic card container that renders a background
/// image (with configurable opacity, alignment, fit, and gradient overlay)
/// behind foreground content.
class RoundedImageCard extends StatelessWidget {
  final String imageAsset;
  final Widget child;
  final double borderRadius;
  final double? height;
  final EdgeInsetsGeometry padding;
  final BoxFit imageFit;
  final AlignmentGeometry imageAlignment;
  final double imageOpacity;
  final double imageScale;
  final Color? backgroundColor;
  final Gradient? backgroundGradient;
  final Gradient? overlayGradient;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const RoundedImageCard({
    super.key,
    required this.imageAsset,
    required this.child,
    this.borderRadius = 22,
    this.height,
    this.padding = const EdgeInsets.all(16),
    this.imageFit = BoxFit.cover,
    this.imageAlignment = Alignment.centerRight,
    this.imageOpacity = 1.0,
    this.imageScale = 1.0,
    this.backgroundColor,
    this.backgroundGradient,
    this.overlayGradient,
    this.border,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderInset = border != null ? border!.dimensions.horizontal / 2 : 0.0;
    final innerRadius = (borderRadius - borderInset).clamp(0.0, borderRadius);

    Widget backgroundImage = Image.asset(
      imageAsset,
      width: double.infinity,
      height: double.infinity,
      fit: imageFit,
      alignment: imageAlignment,
      gaplessPlayback: true,
    );

    if (imageScale != 1.0) {
      backgroundImage = Transform.scale(
        scale: imageScale,
        child: backgroundImage,
      );
    }

    if (imageOpacity < 1.0) {
      backgroundImage = Opacity(
        opacity: imageOpacity,
        child: backgroundImage,
      );
    }

    final cardBody = Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: backgroundGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Stack(
          children: [
            Positioned.fill(child: backgroundImage),
            if (overlayGradient != null)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: overlayGradient),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );

    if (onTap == null) return cardBody;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: cardBody,
    );
  }
}

/// Global circular or rounded container for displaying an asset image or badge
/// with optional background tint, border, opacity, and size.
class RoundedImageContainer extends StatelessWidget {
  final String imageAsset;
  final double size;
  final double? borderRadius;
  final bool isCircle;
  final double opacity;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final BoxBorder? border;
  final BoxFit fit;

  const RoundedImageContainer({
    super.key,
    required this.imageAsset,
    this.size = 48,
    this.borderRadius,
    this.isCircle = false,
    this.opacity = 1.0,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
    this.border,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      imageAsset,
      width: size,
      height: size,
      fit: fit,
    );

    final content = opacity < 1.0
        ? Opacity(opacity: opacity, child: image)
        : image;

    if (backgroundColor == null && border == null && padding == EdgeInsets.zero) {
      if (isCircle) {
        return ClipOval(child: content);
      }
      if (borderRadius != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius!),
          child: content,
        );
      }
      return SizedBox(width: size, height: size, child: content);
    }

    return Container(
      width: size,
      height: size,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle
            ? null
            : BorderRadius.circular(borderRadius ?? 14),
        border: border,
      ),
      alignment: Alignment.center,
      child: content,
    );
  }
}
