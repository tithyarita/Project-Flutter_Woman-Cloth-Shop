import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';

/// Older carts, wishlists and orders in Firestore still hold these paths.
const Map<String, String> _renamedImages = {
  'assets/images/dress2.png': 'assets/images/dress2.webp',
  'assets/images/dress3.png': 'assets/images/dress3.webp',
  'assets/images/top1.png': 'assets/images/top1-photo.webp',
  'assets/images/top2.png': 'assets/images/top2-photo.webp',
  'assets/tops/top1.jpg': 'assets/images/top1.webp',
  'assets/tops/top2.jpg': 'assets/images/top2.jpg',
  'assets/tops/top3.jpg': 'assets/images/top3.webp',
};

String resolveImagePath(String path) {
  final clean = path.replaceFirst(RegExp(r'^(\.\./)+'), '');
  return _renamedImages[clean] ?? clean;
}

/// An asset image decoded near its display size, with a placeholder on error.
class AppImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  /// Widest size, in logical pixels, that the image needs to be decoded at.
  final double? decodeWidth;

  const AppImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.decodeWidth,
  });

  @override
  Widget build(BuildContext context) {
    final decode = decodeWidth;
    return Image.asset(
      resolveImagePath(path),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      gaplessPlayback: true,
      cacheWidth: decode == null
          ? null
          : (decode * MediaQuery.devicePixelRatioOf(context)).round(),
      // A soft placeholder that fades into the photo once it is ready.
      frameBuilder: (_, child, frame, wasLoaded) => wasLoaded
          ? child
          : ColoredBox(
              color: frame == null
                  ? AppColors.surfaceMuted
                  : const Color(0x00000000),
              child: AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 250),
                child: child,
              ),
            ),
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.surfaceMuted,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

/// A product photo. Outfit shots fill the frame; cut-outs on a plain
/// background are shown whole, so bags and skirts aren't cropped.
class ProductPhoto extends StatelessWidget {
  final String path;
  final double decodeWidth;

  const ProductPhoto(this.path, {super.key, this.decodeWidth = 400});

  @override
  Widget build(BuildContext context) {
    final isOutfitShot = path.contains('/fashion');
    return ColoredBox(
      color: Colors.white,
      child: SizedBox.expand(
        child: AppImage(
          path,
          fit: isOutfitShot ? BoxFit.cover : BoxFit.contain,
          alignment: isOutfitShot ? const Alignment(0, -0.6) : Alignment.center,
          decodeWidth: decodeWidth,
        ),
      ),
    );
  }
}
