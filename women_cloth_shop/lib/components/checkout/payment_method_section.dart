import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentMethodSection extends StatelessWidget {
  final String selectedPayment;
  final Function(String) onPaymentChanged;

  const PaymentMethodSection({
    super.key,
    required this.selectedPayment,
    required this.onPaymentChanged,
  });

  static const Color darkText = AppColors.text;
  static const Color accent = AppColors.accent;

  Widget _buildOption({
    required String id,
    required IconData icon,
    required String title,
  }) {
    final isSelected = selectedPayment == id;

    return GestureDetector(
      onTap: () => onPaymentChanged(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? accent : AppColors.border,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(AppRadius.small),
          color: isSelected ? accent.withOpacity(0.08) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: darkText),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
                color: darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // TITLE (FIXED FONT)
        Text(
          'Payment Method',
          style: GoogleFonts.inter(
            fontSize: AppText.title,
            fontWeight: FontWeight.w700,
            color: darkText,
          ),
        ),

        const SizedBox(height: 16),

        _buildOption(
          id: 'visa',
          icon: Icons.credit_card,
          title: 'Visa Card',
        ),

        const SizedBox(height: 12),

        _buildOption(
          id: 'khqr',
          icon: Icons.qr_code,
          title: 'KHQR',
        ),

        const SizedBox(height: 12),

        _buildOption(
          id: 'cod',
          icon: Icons.local_shipping,
          title: 'Cash on Delivery',
        ),
      ],
    );
  }
}
