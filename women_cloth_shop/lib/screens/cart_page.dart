import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/app_image.dart';

import '../components/checkout/price_breakdown.dart';
import '../components/glass_bottom_nav_widget.dart';
import '../models/cart_store.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  void _removeItem(String id, String color, String size) {
    removeFromCart(id, color, size);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cartChanges,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: darkText),
        title: Text(
          'Your Bag',
          style: GoogleFonts.inter(
            fontSize: AppText.title,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // CART ITEMS
            if (cart.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Center(
                  child: Text(
                    'Your bag is empty.',
                    style: GoogleFonts.inter(
                      fontSize: AppText.body,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              )
            else
              Column(
                children: List.generate(cart.length, (index) {
                  final item = cart[index];

                  return Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.small),
                          child: AppImage(
                            item.image,
                            decodeWidth: 140,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: GoogleFonts.inter(
                                  fontSize: AppText.body,
                                  fontWeight: FontWeight.w700,
                                  color: darkText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.price,
                                style: GoogleFonts.inter(
                                  fontSize: AppText.body,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.optionsLabel,
                                style: GoogleFonts.inter(
                                  fontSize: AppText.body,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => _removeItem(
                                item.id,
                                item.color,
                                item.size,
                              ),
                              icon: const Icon(Icons.close),
                            ),
                            const SizedBox(height: 25),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(AppRadius.large),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      setCartQuantity(item, item.quantity - 1);
                                    },
                                    child: const Icon(Icons.remove, size: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Text('${item.quantity}'),
                                  const SizedBox(width: 10),
                                  GestureDetector(
                                    onTap: () {
                                      setCartQuantity(item, item.quantity + 1);
                                    },
                                    child: const Icon(Icons.add, size: 18),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                }),
              ),

            const SizedBox(height: 20),

            // ORDER SUMMARY
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Order Summary',
                    style: GoogleFonts.inter(
                      fontSize: AppText.title,
                      fontWeight: FontWeight.w700,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PriceBreakdown(
                    subtotal: cartSubtotal,
                    tax: cartTax,
                    total: cartTotal,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => Navigator.pushNamed(context, '/checkout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.large),
                      ),
                    ),
                    child: Text(
                      'PROCEED TO CHECKOUT',
                      style: GoogleFonts.inter(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlassBottomNavWidget(selectedIndex: 2),
    );
  }
}
