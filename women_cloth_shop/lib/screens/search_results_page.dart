import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/app_image.dart';
import '../data/product_catalog.dart';
import '../models/product.dart';
import '../screens/product_detail_page.dart';
import '../components/glass_bottom_nav_widget.dart';

class SearchResultsPage extends StatefulWidget {
  final String query;

  const SearchResultsPage({super.key, required this.query});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late List<MapEntry<String, Map<String, dynamic>>> _results;

  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;
  static const Color bgLight = AppColors.background;

  @override
  void initState() {
    super.initState();
    _search(widget.query);
  }

  void _search(String query) {
    final lowerQuery = query.toLowerCase();
    final allProducts = ProductCatalog.getAllProducts().entries.toList();
    setState(() {
      _results = allProducts.where((entry) {
        final name = (entry.value['name'] as String).toLowerCase();
        final material =
            (entry.value['material'] as String?)?.toLowerCase() ?? '';
        final origin = (entry.value['origin'] as String?)?.toLowerCase() ?? '';
        return name.contains(lowerQuery) ||
            material.contains(lowerQuery) ||
            origin.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkText),
        title: Text(
          'Search Results',
          style: GoogleFonts.inter(
            fontSize: AppText.title,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search info bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${_results.length} result${_results.length == 1 ? '' : 's'} for "${widget.query}"',
                  style: GoogleFonts.inter(
                    fontSize: AppText.body,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Results
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: AppColors.border,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: GoogleFonts.inter(
                            fontSize: AppText.title,
                            fontWeight: FontWeight.w600,
                            color: darkText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search term',
                          style: GoogleFonts.inter(
                            fontSize: AppText.body,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final entry = _results[index];
                      final product = entry.value;
                      final images = List<String>.from(product['images'] ?? []);
                      final image = images.isNotEmpty ? images.first : '';
                      final name = product['name'] ?? '';
                      final price = product['price'] ?? '';
                      final rating = (product['rating'] ?? 0).toDouble();
                      final reviews = product['reviews'] ?? 0;
                      final material = product['material'] ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailPage(productId: entry.key),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Image
                                ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(AppRadius.medium)),
                                  child: AppImage(
                                    image,
                                    decodeWidth: 200,
                                    width: 100,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Info
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: GoogleFonts.inter(
                                            fontSize: AppText.title,
                                            fontWeight: FontWeight.w700,
                                            color: darkText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        if (material.isNotEmpty)
                                          Text(
                                            material,
                                            style: GoogleFonts.inter(
                                              fontSize: AppText.caption,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(Icons.star,
                                                size: 14,
                                                color: AppColors.star),
                                            const SizedBox(width: 4),
                                            Text(
                                              '$rating ($reviews)',
                                              style: GoogleFonts.inter(
                                                fontSize: AppText.caption,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          price,
                                          style: GoogleFonts.inter(
                                            fontSize: AppText.title,
                                            fontWeight: FontWeight.bold,
                                            color: accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 16),
                                  child: Icon(
                                    Icons.chevron_right,
                                    color: AppColors.border,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }
}
