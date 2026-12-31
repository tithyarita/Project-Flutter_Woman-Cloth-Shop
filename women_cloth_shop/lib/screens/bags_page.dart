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

class BagsPage extends StatefulWidget {
  const BagsPage({super.key});

  @override
  State<BagsPage> createState() => _BagsPageState();
}

class _BagsPageState extends State<BagsPage> {
  PriceFilter _priceFilter = const PriceFilter();
  bool _isMenuOpen = false;

  void _closeMenu() {
    setState(() => _isMenuOpen = false);
  }

  static const Color backgroundColor = AppColors.background;
  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  List<Product> get allPants => const [
    Product(
      id: "product_pants_001",
      name: "White Short Pant",
      price: "\$89",
      image: "assets/images/pant1.jpg",
      rating: 4.7,
      reviewCount: 178,
    ),
    Product(
      id: "product_pants_002",
      name: "Pink Short Pant",
      price: "\$79",
      image: "assets/images/pant2.jpg",
      rating: 4.5,
      reviewCount: 143,
    ),
    Product(
      id: "product_pants_003",
      name: "Short Jean",
      price: "\$99",
      image: "assets/images/pant3.webp",
      rating: 4.8,
      reviewCount: 96,
    ),
    Product(
      id: "product_pants_004",
      name: "White Long Pant",
      price: "\$89",
      image: "assets/images/pant4.jpg",
      rating: 4.7,
      reviewCount: 178,
    ),
    Product(
      id: "product_pants_005",
      name: "Long Jean",
      price: "\$79",
      image: "assets/images/pant5.webp",
      rating: 4.5,
      reviewCount: 143,
    ),
    Product(
      id: "product_pants_006",
      name: "Long Pink Pilate Pant",
      price: "\$99",
      image: "assets/images/pant6.jpg",
      rating: 4.8,
      reviewCount: 96,
    ),
  ];

  List<Product> get filteredPants {
    if (!_priceFilter.isActive) return allPants;
    return allPants.where((p) => _priceFilter.matches(p.priceValue)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pants = filteredPants;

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
                  const CategoryListWidget(activeIndex: 4),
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
                        child: const PantIcon(
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Pants",
                            style: GoogleFonts.comfortaa(
                              fontSize: AppText.heading,
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          Text(
                            "${pants.length} items",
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
                    child: pants.isEmpty
                        ? Center(
                            child: Text(
                              "No products in this price range",
                              style: GoogleFonts.inter(
                                fontSize: AppText.body,
                                color: AppColors.textMuted,
                              ),
                            ),
                          )
                        : ProductGrid(products: pants),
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