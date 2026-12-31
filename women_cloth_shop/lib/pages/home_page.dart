import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';

import '../components/navigation_bar_widget.dart';
import '../components/search_bar_widget.dart';
import '../components/category_list_widget.dart';
import '../components/section_title_widget.dart';
import '../components/featured_card_widget.dart';
import '../components/trending_section.dart';
import '../components/product_grid.dart';
import '../components/footer_widget.dart';
import '../components/glass_bottom_nav_widget.dart';
import '../components/menu_overlay_widget.dart';

import '../data/products.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const Color backgroundColor = AppColors.background;
  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isMenuOpen = false;

  void _closeMenu() {
    setState(() => _isMenuOpen = false);
  }

  final GlobalKey _productsTitle = GlobalKey();

  void _showProducts() {
    final target = _productsTitle.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final side = pagePadding(context);
    Widget padded(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: child,
        );

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const GlassBottomNavWidget(selectedIndex: 0),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      padded(NavigationBarWidget(
                        onMenuTap: () => setState(() => _isMenuOpen = true),
                      )),
                      const SizedBox(height: 8),
                      padded(const SearchBarWidget()),
                      const SizedBox(height: 20),
                      padded(const CategoryListWidget()),
                      const SizedBox(height: 24),
                      padded(FeaturedCardWidget(onTap: _showProducts)),
                      const SizedBox(height: 36),
                      padded(const SectionTitleWidget(title: 'Trending now')),
                      const SizedBox(height: 16),
                      TrendingSection(
                        products: ProductData.products,
                        sidePadding: side,
                      ),
                      const SizedBox(height: 40),
                      padded(SectionTitleWidget(
                        key: _productsTitle,
                        title: 'All products',
                      )),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                // Builds product cards only as they scroll into view.
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  sliver: const ProductSliverGrid(),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 24,
                      bottom: MediaQuery.paddingOf(context).bottom + 90,
                    ),
                    child: const FooterWidget(),
                  ),
                ),
              ],
            ),
          ),
          if (_isMenuOpen) MenuOverlayWidget(onClose: _closeMenu),
        ],
      ),
    );
  }
}
