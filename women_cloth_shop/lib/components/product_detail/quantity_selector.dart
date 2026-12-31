import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onQuantityChanged,
  });

  static const Color accent = AppColors.accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              'Quantity',
              style: GoogleFonts.inter(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const Spacer(),
            Container(
              decoration: BoxDecoration(
                color: accent.withOpacity(0.06),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (quantity > 1) {
                        onQuantityChanged(quantity - 1);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: quantity > 1
                            ? accent.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.medium),
                          bottomLeft: Radius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Icon(
                        Icons.remove,
                        size: 18,
                        color: quantity > 1 ? accent : AppColors.border,
                      ),
                    ),
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${quantity}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: AppText.title,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (quantity < 99) {
                        onQuantityChanged(quantity + 1);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.1),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(AppRadius.medium),
                          bottomRight: Radius.circular(AppRadius.medium),
                        ),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 18,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.06),
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          child: Row(
            children: [
              Icon(
                Icons.local_shipping_outlined,
                size: 18,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                'Free shipping on orders over \$100',
                style: GoogleFonts.inter(
                  fontSize: AppText.body,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              )),
            ],
          ),
        ),
      ],
    );
  }
}
