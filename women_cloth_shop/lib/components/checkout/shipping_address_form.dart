import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class ShippingAddressForm extends StatelessWidget {
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController provinceCtrl;
  final TextEditingController phoneCtrl;

  final VoidCallback onPickLocation;

  const ShippingAddressForm({
    super.key,
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.addressCtrl,
    required this.provinceCtrl,
    required this.phoneCtrl,
    required this.onPickLocation,
  });

  static const Color darkText = AppColors.text;

  InputDecoration _style(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.inter(fontSize: AppText.body),
      hintStyle: GoogleFonts.inter(
        fontSize: AppText.body,
        color: AppColors.textMuted,
      ),
      filled: true,
      fillColor: AppColors.surfaceMuted,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide(color: AppColors.surfaceMuted),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.accent),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: AppText.body,
          fontWeight: FontWeight.w700,
          color: darkText,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shipping Address',
            style: GoogleFonts.inter(
              fontSize: AppText.title,
              fontWeight: FontWeight.w700,
              color: darkText,
            ),
          ),

          // ================= NAME =================
          _sectionTitle("Personal Info"),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: firstNameCtrl,
                  decoration: _style('First Name', Icons.person_outline),
                  style: GoogleFonts.inter(fontSize: AppText.body),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: lastNameCtrl,
                  decoration: _style('Last Name', Icons.person),
                  style: GoogleFonts.inter(fontSize: AppText.body),
                ),
              ),
            ],
          ),

          // ================= CONTACT =================
          _sectionTitle("Contact"),
          TextFormField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration:
                _style('Phone Number', Icons.phone_outlined, hint: '+855...'),
            style: GoogleFonts.inter(fontSize: AppText.body),
          ),

          // ================= ADDRESS =================
          _sectionTitle("Address"),
          TextFormField(
            controller: addressCtrl,
            decoration: _style(
              'Street Address',
              Icons.home_outlined,
              hint: 'House 12, Street 271',
            ),
            style: GoogleFonts.inter(fontSize: AppText.body),
          ),

          const SizedBox(height: 10),

          TextFormField(
            controller: provinceCtrl,
            decoration: _style('City / Province', Icons.location_city),
            style: GoogleFonts.inter(fontSize: AppText.body),
          ),

          // ================= LOCATION CHIP =================
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onPickLocation,
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.accent],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.my_location,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "Pick Location",
                      style: GoogleFonts.inter(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
