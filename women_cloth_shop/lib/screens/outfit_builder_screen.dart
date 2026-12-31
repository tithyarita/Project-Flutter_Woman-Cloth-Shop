import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'lookbook_screen.dart';
import '../components/navigation_bar_widget.dart';
import '../components/glass_bottom_nav_widget.dart';

class OutfitBuilderPage extends StatefulWidget {
  final String? presetTitle;
  final String? presetImage;

  const OutfitBuilderPage({
    super.key,
    this.presetTitle,
    this.presetImage,
  });

  @override
  State<OutfitBuilderPage> createState() => _OutfitBuilderPageState();
}

class _OutfitBuilderPageState extends State<OutfitBuilderPage> {
  int selectedTab = 1;
  int bottomIndex = 0;

  final List<Map<String, String>> clothes = [
    {"name": "Turtleneck", "image": "assets/Cashmere Turtleneck.png"},
    {"name": "Cream Blazer", "image": "assets/Cream Blazer.png"},
    {"name": "Double Jacket", "image": "assets/Double Breasted Jacket.png"},
    {"name": "Silk Blouse", "image": "assets/Silk Blouse.png"},
  ];

  List<Map<String, String>> selectedItems = [];

  @override
  void initState() {
    super.initState();

    if (widget.presetTitle?.isNotEmpty == true &&
        widget.presetImage?.isNotEmpty == true) {
      selectedItems.add({
        "name": widget.presetTitle!,
        "image": widget.presetImage!,
      });
    }
  }

  void addItem(Map<String, String> item) {
    setState(() {
      if (!selectedItems.any((e) => e["image"] == item["image"])) {
        selectedItems.add(item);
      }
    });
  }

  void removeItem(String image) {
    setState(() {
      selectedItems.removeWhere((e) => e["image"] == image);
    });
  }

  void saveOutfit() {
    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select at least one item"),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            OutfitPreviewPage(selectedItems: List.from(selectedItems)),
      ),
    ).then((_) {
      setState(() {
        selectedItems.clear();
      });
    });
  }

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

            // TAB SWITCH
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
                        onTap: () {
                          setState(() => selectedTab = 0);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LookbookPage(),
                            ),
                          );
                        },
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
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // SELECTED AREA
                    Container(
                      margin: const EdgeInsets.all(16),
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadius.large),
                      ),
                      child: selectedItems.isEmpty
                          ? Center(
                              child: Text(
                                "Tap clothes to add",
                                style: GoogleFonts.inter(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            )
                          : Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: selectedItems.map((item) {
                                return Stack(
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(AppRadius.medium),
                                        border: Border.all(color: AppColors.textMuted),
                                      ),
                                      child: Image.asset(
                                        item["image"]!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      right: 6,
                                      top: 6,
                                      child: GestureDetector(
                                        onTap: () =>
                                            removeItem(item["image"]!),
                                        child: const Icon(
                                          Icons.close,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                    ),

                    // BUTTONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.textMuted,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              selectedItems.clear();
                            });
                          },
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.inter(fontSize: AppText.body),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: saveOutfit,
                          child: Text(
                            "Save Outfit",
                            style: GoogleFonts.inter(
                              fontSize: AppText.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // CLOTHES LIST
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: clothes.length,
                        itemBuilder: (context, index) {
                          final item = clothes[index];

                          return GestureDetector(
                            onTap: () => addItem(item),
                            child: Container(
                              width: 140,
                              margin: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.medium),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Image.asset(
                                        item["image"]!,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius: BorderRadius.vertical(
                                        bottom: Radius.circular(AppRadius.medium),
                                      ),
                                    ),
                                    child: Text(
                                      item["name"]!,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: AppText.body,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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

//
// ================= PREVIEW PAGE =================
//
class OutfitPreviewPage extends StatelessWidget {
  final List<Map<String, String>> selectedItems;

  const OutfitPreviewPage({
    super.key,
    required this.selectedItems,
  });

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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NavigationBarWidget(
                onMenuTap: () => Navigator.maybePop(context),
              ),
              const SizedBox(height: 24),
              Text(
                "Outfit Preview",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: AppText.display,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Container(
                    width: 320,
                    height: 450,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: AppColors.textMuted),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: selectedItems.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.large),
                            child: Image.asset(
                              selectedItems.first["image"]!,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Center(
                            child: Text(
                              "No outfit selected",
                              style: GoogleFonts.inter(
                                color: AppColors.textMuted,
                                fontSize: AppText.title,
                                fontWeight: FontWeight.w500,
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

      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }
}