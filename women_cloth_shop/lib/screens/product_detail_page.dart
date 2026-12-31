import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/product_detail/image_gallery.dart';
import '../components/product_detail/color_swatches.dart';
import '../components/product_detail/size_selector.dart';
import '../components/product_detail/model_info_note.dart';
import '../components/product_detail/buy_bar.dart';
import '../components/product_detail/quantity_selector.dart';
import '../components/product_detail/style_it_with.dart';
import '../components/product_detail/customer_reviews.dart';
import '../models/customer_review.dart';

import '../models/wishlist_store.dart';
import '../models/cart_store.dart';
import '../models/product.dart';
import '../models/related_item.dart';
import '../services/messenger.dart';
import '../data/product_catalog.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;

  /// Matches the tapped card's photo, to animate it into this page.
  final Object? heroTag;

  const ProductDetailPage({super.key, required this.productId, this.heroTag});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late String _selectedSize;
  late String _selectedColor;
  int _quantity = 1;

  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  Map<String, dynamic> get productData =>
      ProductCatalog.getById(widget.productId);

  @override
  void initState() {
    super.initState();
    final colors = List<Map<String, String>>.from(productData['colors']);
    final sizes = List<String>.from(productData['sizes']);
    _selectedSize = sizes.contains('M') ? 'M' : sizes.first;
    _selectedColor = colors.first['name']!;
  }

  void _handleQuantityChanged(int newQuantity) {
    setState(() {
      _quantity = newQuantity;
    });
  }

  void _handleAddToCart() {
    addToCart(CartItem(
      id: widget.productId,
      title: productData['name'],
      price: productData['price'],
      image: productData['images'][0],
      color: _selectedColor,
      size: _selectedSize,
      quantity: _quantity,
    ));
    showAppMessage(
      _quantity > 1 ? 'Added $_quantity to your bag' : 'Added to your bag',
    );
    setState(() => _quantity = 1);
  }

  void _toggleFavorite() {
    if (wishlist.any((w) => w.id == widget.productId)) {
      removeFromWishlistById(widget.productId);
      return;
    }
    addToWishlist(WishlistItem(
      id: widget.productId,
      title: productData['name'],
      price: productData['price'],
      image: productData['images'][0],
      tag: 'Favorite',
    ));
  }

  void _handleRelatedItemTap(String itemId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(productId: itemId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = productData;
    final screen = MediaQuery.sizeOf(context);
    final isWide = screen.width >= 860;
    final gallery = ImageGallery(
      images: List<String>.from(product['images']),
      heroTag: widget.heroTag,
    );

    return Scaffold(
      backgroundColor: isWide ? AppColors.background : Colors.white,
      extendBodyBehindAppBar: !isWide,
      appBar: _buildAppBar(),
      bottomNavigationBar: BuyBar(
        unitPrice: Product(
          id: widget.productId,
          name: product['name'],
          price: product['price'],
        ).priceValue,
        quantity: _quantity,
        onAddToCart: _handleAddToCart,
      ),
      body: isWide
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: pagePadding(context)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.large),
                        child: gallery,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildInfo(product),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height:
                        math.min(screen.width * 4 / 3, screen.height * 0.68),
                    child: gallery,
                  ),
                  // Overlaps the photo slightly, like a sheet pulled over it.
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: _buildInfo(product),
                  ),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    Widget button(IconData icon, String label, VoidCallback onTap,
            {Color color = darkText}) =>
        IconButton(
          tooltip: label,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.92),
          ),
          icon: Icon(icon, size: 20, color: color),
        );

    return AppBar(
      backgroundColor: Colors.transparent,
      leadingWidth: 64,
      leading: Center(
        child: button(
          Icons.arrow_back_ios_new_rounded,
          'Back',
          () => Navigator.maybePop(context),
        ),
      ),
      actions: [
        ListenableBuilder(
          listenable: Listenable.merge([cartChanges, wishlistChanges]),
          builder: (context, _) {
            final isFavorite = wishlist.any((w) => w.id == widget.productId);
            return Row(
              children: [
                button(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  isFavorite ? 'Remove from wishlist' : 'Add to wishlist',
                  _toggleFavorite,
                  color: isFavorite ? AppColors.error : darkText,
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: cart.isNotEmpty,
                  label: Text('${cart.length}'),
                  backgroundColor: AppColors.error,
                  offset: const Offset(-4, 4),
                  child: button(
                    Icons.shopping_bag_outlined,
                    'View bag',
                    () => Navigator.pushNamed(context, '/cart'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildInfo(Map<String, dynamic> product) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.large)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + Price row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'],
                      style: GoogleFonts.comfortaa(
                        fontSize: AppText.heading,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Rating
                    Row(
                      children: [
                        ...List.generate(5, (i) {
                          final rating = (product['rating'] as num).toDouble();
                          return Icon(
                            i + 1 <= rating.round()
                                ? Icons.star
                                : i + 0.5 <= rating
                                    ? Icons.star_half
                                    : Icons.star_border,
                            size: 16,
                            color: AppColors.star,
                          );
                        }),
                        const SizedBox(width: 6),
                        Text(
                          '${product['rating']} (${product['reviews']} reviews)',
                          style: GoogleFonts.inter(
                            fontSize: AppText.body,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    product['price'],
                    style: GoogleFonts.inter(
                      fontSize: AppText.heading,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  if (product['oldPrice'] != null)
                    Text(
                      product['oldPrice'],
                      style: GoogleFonts.inter(
                        fontSize: AppText.body,
                        color: AppColors.textMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Color
          ColorSwatches(
            colors: List<Map<String, String>>.from(product['colors']),
            selectedColor: _selectedColor,
            onColorSelected: (color) {
              setState(() {
                _selectedColor = color;
              });
            },
          ),

          const SizedBox(height: 22),

          // Size
          SizeSelector(
            sizes: List<String>.from(product['sizes']),
            selectedSize: _selectedSize,
            onSizeSelected: (size) {
              setState(() {
                _selectedSize = size;
              });
            },
          ),

          const SizedBox(height: 16),

          if (product['modelHeight'] != null) ...[
            ModelInfoNote(
              modelHeight: product['modelHeight'],
              modelSize: product['modelSize'],
            ),
            const SizedBox(height: 24),
          ],
          if (product['material'] != null) ...[
            _buildDetailsSection(),
            const SizedBox(height: 28),
          ],
          QuantitySelector(
            quantity: _quantity,
            onQuantityChanged: _handleQuantityChanged,
          ),

          const SizedBox(height: 24),

          // Customer Reviews
          CustomerReviews(
            reviews: List<CustomerReview>.from(product['customerReviews']),
          ),

          const SizedBox(height: 20),

          // Style it with
          StyleItWithSection(
            relatedItems: List<RelatedItem>.from(product['relatedItems']),
            onItemTap: _handleRelatedItemTap,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDetailsSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Details',
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Material', productData['material']),
          const Divider(height: 20, color: Colors.black12),
          _buildDetailRow('Care', productData['care']),
          const Divider(height: 20, color: Colors.black12),
          _buildDetailRow('Origin', productData['origin']),
          const Divider(height: 20, color: Colors.black12),
          _buildDetailRow('Lining', productData['lining']),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: AppText.body,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
            child: Text(
          value,
          textAlign: TextAlign.end,
          style: GoogleFonts.inter(
            fontSize: AppText.body,
            color: darkText,
            fontWeight: FontWeight.w600,
          ),
        )),
      ],
    );
  }
}
