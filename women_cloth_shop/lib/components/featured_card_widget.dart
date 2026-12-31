import 'dart:async';
import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';

import 'app_image.dart';

class FeaturedCardWidget extends StatefulWidget {
  final VoidCallback? onTap;

  const FeaturedCardWidget({super.key, this.onTap});

  @override
  State<FeaturedCardWidget> createState() => _FeaturedCardWidgetState();
}

class _FeaturedCardWidgetState extends State<FeaturedCardWidget> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  final List<String> _images = [
    'assets/images/f1.webp',
    'assets/images/promotion5.jpg',
    'assets/images/promotion3.webp',
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      // Don't animate while another tab or page is covering this one.
      if (!mounted ||
          !_pageController.hasClients ||
          !TickerMode.getNotifier(context).value) {
        return;
      }
      if (_currentPage < _images.length - 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      } else {
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: AspectRatio(
          // The banners are about twice as wide as tall, with text near the edges.
          aspectRatio: MediaQuery.sizeOf(context).width < 860 ? 1.9 : 2.6,
          child: Stack(
            children: [
              // PageView of images
              PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: List.generate(_images.length, (i) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    child: AppImage(
                      _images[i],
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  );
                }),
              ),

              // Dots indicator
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_images.length, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentPage == i ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentPage == i
                            ? AppColors.accent
                              : AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
