import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'order_history_page.dart';
import 'setting_page.dart';
import 'wishlist_page.dart';
import 'filter_page.dart';
import 'edit_profile_page.dart';
import '../components/glass_bottom_nav_widget.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/session.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();
  User? _user;
  String? _photoBase64;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    setState(() {
      _user = _authService.currentUser;
    });
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final profile = await _profileService.getProfile();
      if (profile != null && mounted) {
        setState(() {
          _photoBase64 = profile['photoBase64'] as String?;
        });
      }
    } catch (e) {
      debugPrint('Loading the profile photo failed: $e');
    }
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(currentPhotoBase64: _photoBase64),
      ),
    );
    if (result == true) {
      _loadUser();
    }
  }

  static const Color accent = AppColors.accent;
  static const Color darkText = AppColors.text;

  @override
  Widget build(BuildContext context) {
    final name = _user?.displayName ?? "User";
    final email = _user?.email ?? "No email";
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "U";

    return Scaffold(
      backgroundColor: AppColors.background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Profile",
          style: GoogleFonts.inter(
            color: darkText,
            fontWeight: FontWeight.bold,
          ),
        ),

        // FILTER BUTTON NAVIGATION
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textMuted),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FilterPage(),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const GlassBottomNavWidget(selectedIndex: 3),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // PROFILE HEADER (tap to edit)
            GestureDetector(
              onTap: _navigateToEdit,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accent, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 35,
                        backgroundColor: accent.withOpacity(0.2),
                        backgroundImage: _photoBase64 != null
                            ? MemoryImage(base64Decode(_photoBase64!))
                            : null,
                        child: _photoBase64 == null
                            ? Text(
                                initial,
                                style: GoogleFonts.comfortaa(
                                  fontSize: AppText.display,
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: GoogleFonts.inter(
                              fontSize: AppText.title,
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: GoogleFonts.inter(
                              fontSize: AppText.body,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // PERSONAL INFO
            _cardSection(
              title: "Personal Information",
              children: [
                _infoTile(Icons.person_outline, "Full Name", name),
                _infoTile(Icons.email_outlined, "Email", email),
              ],
            ),

            const SizedBox(height: 20),

            // MENU
            _cardSection(
              title: "Account",
              children: [
                _menuTile(
                  Icons.receipt_long,
                  "Order History",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryPage(),
                      ),
                    );
                  },
                ),
                _menuTile(
                  Icons.settings_outlined,
                  "Settings",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsPage(),
                      ),
                    );
                  },
                ),
                _menuTile(
                  Icons.favorite_border,
                  "Wishlist",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WishlistPage(),
                      ),
                    );
                  },
                ),
                _menuTile(
                  Icons.logout,
                  "Logout",
                  isDanger: true,
                  onTap: () => logout(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // CARD SECTION
  Widget _cardSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: AppText.title,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  // INFO TILE
  Widget _infoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: accent),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: AppText.body,
          color: AppColors.textMuted,
        ),
      ),
      subtitle: Text(
        value,
        style: GoogleFonts.inter(
          fontSize: AppText.body,
          fontWeight: FontWeight.w600,
          color: darkText,
        ),
      ),
    );
  }

  // MENU TILE
  Widget _menuTile(
    IconData icon,
    String title, {
    VoidCallback? onTap,
    bool isDanger = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDanger ? AppColors.error : accent,
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: isDanger ? AppColors.error : darkText,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}