import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/product_catalog.dart';
import '../models/cart_store.dart';
import '../models/product.dart';
import '../models/wishlist_store.dart';
import '../screens/product_detail_page.dart';
import '../services/messenger.dart';
import '../theme/app_theme.dart';
import 'app_image.dart';

/// A product photo with its name and price underneath.
class ProductCardWidget extends StatefulWidget {
  final Product product;

  const ProductCardWidget({super.key, required this.product});

  @override
  State<ProductCardWidget> createState() => _ProductCardWidgetState();
}

class _ProductCardWidgetState extends State<ProductCardWidget> {
  /// Unique per card: the same product can appear twice on one page.
  final Object _heroTag = Object();

  Product get _product => widget.product;

  void _toggleFavorite() {
    if (wishlist.any((w) => w.id == _product.id)) {
      removeFromWishlistById(_product.id);
      return;
    }
    addToWishlist(WishlistItem(
      id: _product.id,
      title: _product.name,
      price: _product.price,
      image: _product.coverImage,
      tag: 'Favorite',
    ));
  }

  void _quickAdd() {
    if (cart.any((c) => c.id == _product.id)) {
      showAppMessage('Already in your bag');
      return;
    }
    final size = ProductCatalog.defaultSize(_product.id);
    addToCart(CartItem(
      id: _product.id,
      title: _product.name,
      price: _product.price,
      image: _product.coverImage,
      color: 'Default',
      size: size,
    ));
    showAppMessage(
      size == 'One Size' ? 'Added to your bag' : 'Added to your bag, size $size',
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(
            productId: _product.id,
            heroTag: _heroTag,
          ),
        ),
      ),
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fixed shape, so the grid doesn't jump as photos load.
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: _heroTag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    child: ProductPhoto(_product.coverImage),
                  ),
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([cartChanges, wishlistChanges]),
                  builder: (context, _) => _buildButtons(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _product.price,
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    final isFavorite = wishlist.any((w) => w.id == _product.id);
    final inCart = cart.any((c) => c.id == _product.id);
    return Stack(
      children: [
        Positioned(
          top: 4,
          right: 4,
          child: _RoundButton(
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? AppColors.error : AppColors.text,
            label: isFavorite ? 'Remove from wishlist' : 'Add to wishlist',
            onTap: _toggleFavorite,
          ),
        ),
        Positioned(
          bottom: 4,
          right: 4,
          child: _RoundButton(
            icon: inCart ? Icons.check : Icons.add,
            color: inCart ? AppColors.success : AppColors.text,
            label: inCart ? 'In your bag' : 'Quick add to bag',
            onTap: _quickAdd,
          ),
        ),
      ],
    );
  }
}

/// A small round button with a comfortable touch area.
class _RoundButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _RoundButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: label,
      icon: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      padding: const EdgeInsets.all(6),
    );
  }
}
