import 'package:flutter/material.dart';

import '../models/cart_store.dart';
import '../models/wishlist_store.dart';
import '../screens/cart_page.dart';
import '../screens/profile_page.dart';
import '../screens/wishlist_page.dart';
import '../services/messenger.dart';
import 'home_page.dart';

abstract final class ShellTab {
  static const int shop = 0;
  static const int wishlist = 1;
  static const int cart = 2;
  static const int profile = 3;
}

/// The bottom tab currently shown by [MainShell].
final ValueNotifier<int> shellTab = ValueNotifier<int>(ShellTab.shop);

/// Shows a main tab from anywhere, closing any pages opened on top of it.
void openTab(BuildContext context, int tab) {
  shellTab.value = tab;
  final navigator = Navigator.of(context);
  if (_MainShellState._mountedCount > 0) {
    navigator.popUntil((route) => route.isFirst);
  } else {
    navigator.pushNamedAndRemoveUntil('/shop', (route) => false);
  }
}

/// Keeps the four main tabs alive so each one remembers its scroll position.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static int _mountedCount = 0;

  /// Tabs are only built once they have been opened.
  final Set<int> _opened = {};

  @override
  void initState() {
    super.initState();
    _mountedCount++;
    _loadData();
  }

  @override
  void dispose() {
    _mountedCount--;
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      await Future.wait([
        loadCartFromFirestore(),
        loadWishlistFromFirestore(),
      ]);
    } catch (e) {
      debugPrint('Loading cart and wishlist failed: $e');
      if (!mounted) return;
      showAppMessage(
        "Couldn't load your bag and wishlist.",
        action: SnackBarAction(
          label: 'Retry',
          onPressed: () {
            if (mounted) _loadData();
          },
        ),
      );
    }
  }

  Widget _page(int tab) => switch (tab) {
        ShellTab.wishlist => const WishlistPage(),
        ShellTab.cart => const CartPage(),
        ShellTab.profile => const ProfilePage(),
        _ => const HomePage(),
      };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shellTab,
      builder: (context, current, _) {
        _opened.add(current);
        return PopScope(
          canPop: current == ShellTab.shop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) shellTab.value = ShellTab.shop;
          },
          child: IndexedStack(
            index: current,
            children: [
              for (var tab = 0; tab < 4; tab++)
                TickerMode(
                  enabled: tab == current,
                  child: _opened.contains(tab)
                      ? _page(tab)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        );
      },
    );
  }
}
