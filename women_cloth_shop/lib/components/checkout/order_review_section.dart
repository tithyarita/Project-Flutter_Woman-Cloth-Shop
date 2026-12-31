import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_image.dart';
import '../../models/cart_store.dart';

class OrderReviewSection extends StatelessWidget {
  final List<CartItem> cartItems;

  const OrderReviewSection({super.key, required this.cartItems});

  static const Color darkText = AppColors.text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TITLE (FIXED FONT)
        Text(
          'Review Order',
          style: GoogleFonts.inter(
            fontSize: AppText.title,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),

        const SizedBox(height: 16),

        // ITEMS
        ...cartItems.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: AppColors.surfaceMuted,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AppImage(
                      item.image,
                      decodeWidth: 140,
                      fit: BoxFit.cover,
                    ),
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
                          fontWeight: FontWeight.w600,
                          color: darkText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.optionsLabel,
                        style: GoogleFonts.inter(
                          fontSize: AppText.caption,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.price,
                      style: GoogleFonts.inter(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.w700,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Qty: ${item.quantity}',
                      style: GoogleFonts.inter(
                        fontSize: AppText.caption,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
