import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cart_store.dart';
import '../pages/main_shell.dart';
import '../models/wishlist_store.dart';

class GlassBottomNavWidget extends StatefulWidget {
  final int selectedIndex;

  const GlassBottomNavWidget({super.key, this.selectedIndex = 0});

  @override
  State<GlassBottomNavWidget> createState() => _GlassBottomNavWidgetState();
}

class _GlassBottomNavWidgetState extends State<GlassBottomNavWidget> {
  static const Color accent = AppColors.accent;

  final List<_NavItem> _navItems = [
    _NavItem(
        icon: Icons.store_outlined, activeIcon: Icons.store, label: 'Shop'),
    _NavItem(
        icon: Icons.favorite_outline,
        activeIcon: Icons.favorite,
        label: 'Wishlist'),
    _NavItem(
        icon: Icons.shopping_bag_outlined,
        activeIcon: Icons.shopping_bag,
        label: 'Cart'),
    _NavItem(
        icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([cartChanges, wishlistChanges]),
      builder: (context, _) => _buildBar(context),
    );
  }

  Widget _buildBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        pagePadding(context, min: 16, maxWidth: 520),
        0,
        pagePadding(context, min: 16, maxWidth: 520),
        12,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.97),
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: accent.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final isSelected = i == widget.selectedIndex;
              final badgeCount = i == 1
                  ? wishlist.length
                  : i == 2
                      ? cart.length
                      : 0;

              return Expanded(
                child: GestureDetector(
                  onTap: () => openTab(context, i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    margin: EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: isSelected ? 4 : 0,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accent.withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutBack,
                              child: Icon(
                                isSelected ? item.activeIcon : item.icon,
                                size: isSelected ? 24 : 22,
                                color: isSelected ? accent : AppColors.textMuted,
                              ),
                            ),
                            if (badgeCount > 0)
                              Positioned(
                                right: -8,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                      minWidth: 18, minHeight: 18),
                                  child: Text(
                                    badgeCount > 99 ? '99+' : '$badgeCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: AppText.caption,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: GoogleFonts.inter(
                            fontSize: isSelected ? AppText.caption : AppText.caption,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? accent : AppColors.textMuted,
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
