import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'outfit_builder_screen.dart';
import '../components/navigation_bar_widget.dart';
import '../components/glass_bottom_nav_widget.dart';

class LookbookPage extends StatefulWidget {
  const LookbookPage({super.key});

  @override
  State<LookbookPage> createState() => _LookbookPageState();
}

class _LookbookPageState extends State<LookbookPage> {
  int selectedTab = 0; // 0 = Pre-Styled, 1 = Build Outfit

  final List<Map<String, String>> outfits = [
    {"title": "The Silk Edit", "image": "assets/silk_edit.png"},
    {"title": "Modern Tailoring", "image": "assets/modern_tailoring.png"},
    {"title": "Golden Hour Ease", "image": "assets/golden_hour.png"},
    {"title": "Ephemeral Lovers", "image": "assets/ephemeral_lovers.png"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: NavigationBarWidget(
                onMenuTap: () {},
              ),
            ),

            const SizedBox(height: 12),

            // Pill-shaped toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedTab = 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selectedTab == 0
                                ? AppColors.accent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.large),
                          ),
                          child: Center(
                            child: Text(
                              "Pre-Styled",
                              style: GoogleFonts.inter(
                                fontSize: AppText.body,
                                fontWeight: FontWeight.w600,
                                color: selectedTab == 0
                                    ? Colors.white
                                    : AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => selectedTab = 1);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OutfitBuilderPage(),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: selectedTab == 1
                                ? AppColors.accent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.large),
                          ),
                          child: Center(
                            child: Text(
                              "Build Outfit",
                              style: GoogleFonts.inter(
                                fontSize: AppText.body,
                                fontWeight: FontWeight.w600,
                                color: selectedTab == 1
                                    ? Colors.white
                                    : AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Content depending on tab
            Expanded(
              child: selectedTab == 0
                  ? ListView.builder(
                      itemCount: outfits.length,
                      itemBuilder: (context, index) {
                        final outfit = outfits[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppRadius.medium),
                                  ),
                                  child: Image.asset(
                                    outfit["image"]!,
                                    height: 280,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      Text(
                                        outfit["title"]!,
                                        style: GoogleFonts.cormorantGaramond(
                                          fontSize: AppText.heading,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    OutfitBuilderPage(
                                                      presetTitle:
                                                          outfit["title"],
                                                      presetImage:
                                                          outfit["image"],
                                                    ),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.accent,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(AppRadius.small),
                                            ),
                                          ),
                                          child: Text(
                                            "BUILD THIS LOOK",
                                            style: GoogleFonts.inter(
                                              fontSize: AppText.body,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OutfitBuilderPage(),
                          ),
                        );
                      },
                      child: Container(
                        color: Colors.transparent,
                        child: Center(
                          child: Text(
                            "Build Outfit\n\nTap to start",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }
}