import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/wishlist_page.dart';
import 'screens/cart_page.dart';
import 'screens/checkout_page.dart';
import 'screens/order_confirmation_page.dart';
import 'pages/auth_gate.dart';
import 'pages/main_shell.dart';
import 'services/messenger.dart';
import 'screens/dress_page.dart';
import 'screens/tops_page.dart';
import 'screens/skirts_page.dart';
import 'screens/bags_page.dart';
import 'screens/profile_page.dart';
import 'screens/about_app_page.dart';
import 'screens/contact_page.dart';
import 'screens/booking_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    _loadFonts(),
  ]);
  runApp(const MyApp());
}

/// Loads the bundled fonts first, so text doesn't change font after it appears.
Future<void> _loadFonts() async {
  try {
    await GoogleFonts.pendingFonts([
      for (final weight in const [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
      ])
        GoogleFonts.inter(fontWeight: weight),
      GoogleFonts.comfortaa(fontWeight: FontWeight.w700),
    ]).timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Fonts were not ready at startup: $e');
  }
}

class MyApp extends StatelessWidget {
  /// The first page. Tests replace it, because [AuthGate] needs Firebase.
  final Widget startPage;

  const MyApp({super.key, this.startPage = const AuthGate()});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Women Cloth Shop',
      scaffoldMessengerKey: messengerKey,
      theme: buildAppTheme(),
      // Always start at the login check, even when a web page is refreshed on
      // an inner address such as /#/checkout.
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(
          settings: const RouteSettings(name: '/'),
          builder: (_) => startPage,
        ),
      ],
      routes: {
        '/shop': (context) => const MainShell(),
        '/wishlist': (context) => const WishlistPage(),
        '/dresses': (context) => const DressPage(),
        '/tops': (context) => const TopsPage(),
        '/skirts': (context) => const SkirtsPage(),
        '/bags': (context) => const BagsPage(),
        '/cart': (context) => const CartPage(),
        '/bag': (context) => const CartPage(),
        '/checkout': (context) => const CheckoutPage(),
        '/order_confirmation': (context) => const OrderConfirmationPage(),
        '/profile': (context) => const ProfilePage(),
        '/about': (context) => const AboutAppPage(),
        '/contact': (context) => const ContactPage(),
        '/booking': (context) => const BookingPage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
