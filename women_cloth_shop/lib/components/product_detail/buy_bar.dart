import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

/// Price and Add to Cart, always visible at the bottom of the product page.
class BuyBar extends StatelessWidget {
  final double unitPrice;
  final int quantity;
  final VoidCallback onAddToCart;

  const BuyBar({
    super.key,
    required this.unitPrice,
    required this.quantity,
    required this.onAddToCart,
  });

  String get _total {
    final total = unitPrice * quantity;
    return '\$${total.toStringAsFixed(total == total.roundToDouble() ? 0 : 2)}';
  }

  @override
  Widget build(BuildContext context) {
    final side = pagePadding(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 12, side, 12),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quantity > 1 ? 'Total for $quantity' : 'Price',
                    style: GoogleFonts.inter(
                      fontSize: AppText.caption,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    _total,
                    style: GoogleFonts.inter(
                      fontSize: AppText.heading,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAddToCart,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                  child: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
