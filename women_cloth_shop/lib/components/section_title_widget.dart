import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class SectionTitleWidget extends StatelessWidget {
  final String title;

  const SectionTitleWidget({
    super.key,
    required this.title,
  });

  static const Color darkText = AppColors.text;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.comfortaa(
        fontSize: AppText.heading,
        fontWeight: FontWeight.bold,
        color: darkText,
      ),
    );
  }
}