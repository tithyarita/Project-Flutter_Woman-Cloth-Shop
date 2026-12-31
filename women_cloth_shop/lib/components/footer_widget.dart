import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});

  static const Color darkText = AppColors.text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 30,
      ),
      child: Column(
        children: [
          Text(
            "NEARY",
            style: GoogleFonts.comfortaa(
              fontSize: AppText.heading,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "© 2026 NEARY. All rights reserved.",
          ),
        ],
      ),
    );
  }
}