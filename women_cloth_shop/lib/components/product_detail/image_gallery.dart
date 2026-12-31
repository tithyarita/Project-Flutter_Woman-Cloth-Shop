import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_image.dart';

/// Edge-to-edge product photos. Swipe to see more when there are several.
class ImageGallery extends StatefulWidget {
  final List<String> images;

  /// Matches the tapped card's photo, to animate it into this page.
  final Object? heroTag;

  const ImageGallery({super.key, required this.images, this.heroTag});

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  int _page = 0;

  Widget _photo(int index) {
    final photo = ProductPhoto(widget.images[index], decodeWidth: 700);
    if (index != 0 || widget.heroTag == null) return photo;
    return Hero(tag: widget.heroTag!, child: photo);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.images.length;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: count,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (_, index) => _photo(index),
        ),
        if (count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: Semantics(
              label: 'Photo ${_page + 1} of $count',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.accent
                            : AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
