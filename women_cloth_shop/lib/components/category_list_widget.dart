import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/dress_page.dart';
import '../screens/tops_page.dart';
import '../screens/skirts_page.dart';
import '../screens/bags_page.dart';
import '../pages/main_shell.dart';
import 'category_icons.dart';

class CategoryListWidget extends StatelessWidget {
  final int activeIndex;

  const CategoryListWidget({
    super.key,
    this.activeIndex = 0,
  });

  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  @override
  Widget build(BuildContext context) {
    final categories = [
      _CategoryItem(
        label: "All",
        icon: Icons.grid_view_rounded,
        page: () => const MainShell(),
      ),
      _CategoryItem(
        label: "Dresses",
        icon: Icons.woman_2_outlined,
        customIcon: (color) => DressIcon(size: 15, color: color),
        page: () => const DressPage(),
      ),
      _CategoryItem(
        label: "Tops",
        icon: Icons.checkroom_outlined,
        customIcon: (color) => TopIcon(size: 15, color: color),
        page: () => const TopsPage(),
      ),
      _CategoryItem(
        label: "Skirts",
        icon: Icons.skateboarding_outlined,
        customIcon: (color) => SkirtIcon(size: 15, color: color),
        page: () => const SkirtsPage(),
      ),
      _CategoryItem(
        label: "Pants",
        icon: Icons.accessibility_new_outlined,
        customIcon: (color) => PantIcon(size: 15, color: color),
        page: () => const BagsPage(),
      ),
    ];

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = categories[index];
          final isActive = index == activeIndex;

          return GestureDetector(
            onTap: () {
              if (index == activeIndex) return;
              if (index == 0) {
                openTab(context, ShellTab.shop);
                return;
              }
              final route = MaterialPageRoute<void>(
                builder: (_) => item.page(),
              );
              // Keep the main tabs underneath when leaving the shop.
              if (activeIndex == 0) {
                Navigator.push(context, route);
              } else {
                Navigator.pushReplacement(context, route);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isActive ? accent : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(
                  color: isActive ? accent : Colors.black.withOpacity(0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isActive ? 0.1 : 0.03),
                    blurRadius: isActive ? 8 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  item.customIcon != null
                      ? item.customIcon!(isActive ? Colors.white : accent)
                      : Icon(
                          item.icon,
                          size: 15,
                          color: isActive ? Colors.white : accent,
                        ),
                  const SizedBox(width: 6),
                  Text(
                    item.label,
                    style: GoogleFonts.inter(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w700,
                      color: isActive ? Colors.white : darkText,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryItem {
  final String label;
  final IconData icon;
  final Widget Function(Color)? customIcon;
  final Widget Function() page;

  const _CategoryItem({
    required this.label,
    required this.icon,
    this.customIcon,
    required this.page,
  });
}