import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';
import '../components/product_grid.dart';
import '../components/navigation_bar_widget.dart';
import '../components/search_bar_widget.dart';
import '../components/category_list_widget.dart';
import '../components/glass_bottom_nav_widget.dart';
import '../components/category_icons.dart';
import '../components/filter_bottom_sheet.dart';
import '../components/menu_overlay_widget.dart';

class DressPage extends StatefulWidget {
  const DressPage({super.key});

  @override
  State<DressPage> createState() => _DressPageState();
}

class _DressPageState extends State<DressPage> {
  PriceFilter _priceFilter = const PriceFilter();
  bool _isMenuOpen = false;

  void _closeMenu() {
    setState(() => _isMenuOpen = false);
  }

  static const Color backgroundColor = AppColors.background;
  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  List<Product> get allDresses => const [
    Product(
      id: "product_dress_001",
      name: "Summer Floral Dress",
      price: "\$79",
      image: "assets/images/dress1.jpg",
      rating: 4.7,
      reviewCount: 156,
    ),
    Product(
      id: "product_dress_002",
      name: "Elegant Evening Dress",
      price: "\$99",
      image: "assets/images/dress2.webp",
      rating: 4.6,
      reviewCount: 134,
    ),
    Product(
      id: "product_dress_003",
      name: "Casual Day Dress",
      price: "\$59",
      image: "assets/images/dress3.webp",
      rating: 4.4,
      reviewCount: 98,
    ),
    Product(
      id: "product_dress_004",
      name: "Elegant Blue Evening Dress",
      price: "\$59",
      image: "assets/images/dress4.jpg",
      rating: 4.4,
      reviewCount: 98,
    ),
    Product(
      id: "product_dress_005",
      name: "Casual Yellow Day Dress",
      price: "\$59",
      image: "assets/images/dress7.jpg",
      rating: 4.4,
      reviewCount: 98,
    ),
    Product(
      id: "product_dress_006",
      name: "Girly Pink Day Dress",
      price: "\$59",
      image: "assets/images/dress8.jpg",
      rating: 4.4,
      reviewCount: 98,
    ),
  ];

  List<Product> get filteredDresses {
    if (!_priceFilter.isActive) return allDresses;
    return allDresses.where((p) => _priceFilter.matches(p.priceValue)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dresses = filteredDresses;

    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: true,
      bottomNavigationBar: const GlassBottomNavWidget(),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                pagePadding(context),
                10,
                pagePadding(context),
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NavigationBarWidget(
                    onMenuTap: () => setState(() => _isMenuOpen = true),
                  ),
                  const SizedBox(height: 15),
                  const SearchBarWidget(),
                  const SizedBox(height: 20),
                  const CategoryListWidget(activeIndex: 1),
                  const SizedBox(height: 22),

                  // Section header with count
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(AppRadius.small),
                        ),
                        child: const DressIcon(
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Dresses",
                            style: GoogleFonts.comfortaa(
                              fontSize: AppText.heading,
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          Text(
                            "${dresses.length} items",
                            style: GoogleFonts.inter(
                              fontSize: AppText.caption,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Filter chip
                      GestureDetector(
                        onTap: () => FilterBottomSheet.show(
                          context,
                          currentFilter: _priceFilter,
                          onApply: (filter) => setState(() => _priceFilter = filter),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _priceFilter.isActive ? accent : Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                            border: Border.all(
                              color: _priceFilter.isActive
                                  ? accent
                                  : Colors.black.withOpacity(0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.tune,
                                size: 16,
                                color: _priceFilter.isActive ? Colors.white : accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _priceFilter.isActive ? "Filtered" : "Filter",
                                style: GoogleFonts.inter(
                                  fontSize: AppText.body,
                                  fontWeight: FontWeight.w600,
                                  color: _priceFilter.isActive ? Colors.white : darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Product grid
                  Expanded(
                    child: dresses.isEmpty
                        ? Center(
                            child: Text(
                              "No products in this price range",
                              style: GoogleFonts.inter(
                                fontSize: AppText.body,
                                color: AppColors.textMuted,
                              ),
                            ),
                          )
                        : ProductGrid(products: dresses),
                  ),
                ],
              ),
            ),
          ),
          // === MENU OVERLAY ===
          if (_isMenuOpen)
            MenuOverlayWidget(
              onClose: _closeMenu,
            ),
        ],
      ),
    );
  }
}