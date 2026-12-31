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

class TopsPage extends StatefulWidget {
  const TopsPage({super.key});

  @override
  State<TopsPage> createState() => _TopsPageState();
}

class _TopsPageState extends State<TopsPage> {
  PriceFilter _priceFilter = const PriceFilter();
  bool _isMenuOpen = false;

  void _closeMenu() {
    setState(() => _isMenuOpen = false);
  }

  static const Color backgroundColor = AppColors.background;
  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  List<Product> get allTops => const [
    Product(
      id: "product_top_001",
      name: "Oversized Shirt",
      price: "\$59",
      image: "assets/images/top1.webp",
      rating: 4.5,
      reviewCount: 87,
    ),
    Product(
      id: "product_top_002",
      name: "Crop Top",
      price: "\$39",
      image: "assets/images/top2.jpg",
      rating: 4.2,
      reviewCount: 64,
    ),
    Product(
      id: "product_top_003",
      name: "Silk Blouse",
      price: "\$69",
      image: "assets/images/top3.webp",
      rating: 4.8,
      reviewCount: 203,
    ),
    Product(
      id: "product_top_004",
      name: "Oversized Shirt",
      price: "\$59",
      image: "assets/images/top6.jpg",
      rating: 4.5,
      reviewCount: 87,
    ),
    Product(
      id: "product_top_005",
      name: "Crop Top",
      price: "\$39",
      image: "assets/images/top4.webp",
      rating: 4.2,
      reviewCount: 64,
    ),
    Product(
      id: "product_top_006",
      name: "Silk Blouse",
      price: "\$69",
      image: "assets/images/top7.jpg",
      rating: 4.8,
      reviewCount: 203,
    ),
  ];

  List<Product> get filteredTops {
    if (!_priceFilter.isActive) return allTops;
    return allTops.where((p) => _priceFilter.matches(p.priceValue)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tops = filteredTops;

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
                  const CategoryListWidget(activeIndex: 2),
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
                        child: const TopIcon(
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tops",
                            style: GoogleFonts.comfortaa(
                              fontSize: AppText.heading,
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          Text(
                            "${tops.length} items",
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
                    child: tops.isEmpty
                        ? Center(
                            child: Text(
                              "No products in this price range",
                              style: GoogleFonts.inter(
                                fontSize: AppText.body,
                                color: AppColors.textMuted,
                              ),
                            ),
                          )
                        : ProductGrid(products: tops),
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