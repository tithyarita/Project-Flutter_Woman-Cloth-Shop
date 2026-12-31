import 'package:flutter/material.dart';

import '../login_page.dart';
import '../models/cart_store.dart';
import '../models/order_store.dart';
import '../models/wishlist_store.dart';
import '../pages/main_shell.dart';
import 'auth_service.dart';
import 'messenger.dart';

/// Signs out, forgets this user's data on the device and opens the login page.
Future<void> logout(BuildContext context) async {
  final navigator = Navigator.of(context);
  try {
    await AuthService().signOut();
  } catch (e) {
    debugPrint('Logout failed: $e');
    showAppMessage("Couldn't log out. Please try again.");
    return;
  }

  resetCartCache();
  resetWishlistCache();
  resetOrderCache();
  shellTab.value = ShellTab.shop;

  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (route) => false,
  );
}
