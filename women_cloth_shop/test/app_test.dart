import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:women_cloth_shop/components/category_list_widget.dart';
import 'package:women_cloth_shop/components/product_card.dart';
import 'package:women_cloth_shop/components/product_detail/image_gallery.dart';
import 'package:women_cloth_shop/components/reset_password_dialog.dart';
import 'package:women_cloth_shop/data/product_catalog.dart';
import 'package:women_cloth_shop/data/products.dart';
import 'package:women_cloth_shop/data/products_grid.dart';
import 'package:women_cloth_shop/login_page.dart';
import 'package:women_cloth_shop/main.dart';
import 'package:women_cloth_shop/models/cart_store.dart';
import 'package:women_cloth_shop/models/wishlist_store.dart';
import 'package:women_cloth_shop/pages/main_shell.dart';
import 'package:women_cloth_shop/screens/bags_page.dart';
import 'package:women_cloth_shop/screens/cart_page.dart';
import 'package:women_cloth_shop/screens/checkout_page.dart';
import 'package:women_cloth_shop/screens/dress_page.dart';
import 'package:women_cloth_shop/screens/product_detail_page.dart';
import 'package:women_cloth_shop/screens/skirts_page.dart';
import 'package:women_cloth_shop/screens/tops_page.dart';
import 'package:women_cloth_shop/services/firestore_service.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';

import 'fake_firestore.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openApp(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: buildAppTheme(),
    home: home,
    routes: {
      '/cart': (_) => const CartPage(),
      '/order_confirmation': (_) => const Scaffold(body: Text('Confirmed')),
    },
  ));
  await settle(tester);
}

Finder tabNamed(String label) => find.text(label).hitTestable();

void main() {
  late FakeFirestore saved;

  setUp(() {
    // Fails the test if a font isn't bundled with the app.
    GoogleFonts.config.allowRuntimeFetching = false;
    resetCartCache();
    resetWishlistCache();
    shellTab.value = ShellTab.shop;
    firestoreService = saved = FakeFirestore();
  });

  testWidgets('the whole app starts and its page addresses work',
      (tester) async {
    await tester.pumpWidget(const MyApp(startPage: LoginPage()));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(LoginPage), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamedAndRemoveUntil('/shop', (route) => false);
    await settle(tester);
    expect(find.byType(MainShell), findsOneWidget);
    navigator.pushNamed('/cart');
    await settle(tester);
    expect(find.byType(CartPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tabs keep scroll position and badges stay current',
      (tester) async {
    await openApp(tester, const MainShell());
    ScrollPosition position() => tester
        .state<ScrollableState>(find
            .descendant(
              of: find.byType(CustomScrollView, skipOffstage: false),
              matching: find.byType(Scrollable, skipOffstage: false),
            )
            .first)
        .position;
    position().jumpTo(300);
    await settle(tester);

    await tester.tap(tabNamed('Cart'));
    await settle(tester);
    expect(find.text('Your bag is empty.'), findsOneWidget);

    addToCart(testItem());
    await settle(tester);
    expect(find.text('Summer Dress').hitTestable(), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add).hitTestable());
    await settle(tester);
    expect(saved.cartQuantities.values, [2]);

    // System back returns to the shop instead of leaving the app.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(shellTab.value, ShellTab.shop);
    expect(position().pixels, 300);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wishlist updates live and can remove any product',
      (tester) async {
    shellTab.value = ShellTab.wishlist;
    await openApp(tester, const MainShell());
    addToWishlist(const WishlistItem(
      id: 'product_001',
      title: 'Summer Dress',
      price: r'$30',
      image: '../../assets/images/top1.webp',
      tag: 'Favorite',
    ));
    await settle(tester);
    expect(find.text('1 saved'), findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byType(GridView),
      matching: find.byIcon(Icons.favorite),
    ));
    await settle(tester);
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(saved.wishlistIds, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category pages and products open and return to the tabs',
      (tester) async {
    await openApp(tester, const MainShell());
    await tester.tap(tabNamed('Tops'));
    await settle(tester);
    expect(find.byType(TopsPage), findsOneWidget);

    await tester.tap(find.byType(ProductCardWidget).first);
    await settle(tester);
    expect(find.byType(ProductDetailPage), findsOneWidget);

    // Add to Cart is on screen without scrolling.
    await tester.tap(find.text('Add to Cart').hitTestable());
    await settle(tester);
    expect(saved.cartQuantities.values, [1]);
    await tester.tap(find.byTooltip('View bag'));
    await settle(tester);
    expect(find.text('Your Bag'), findsOneWidget);
    expect(find.text('Oversized Shirt').hitTestable(), findsOneWidget);

    await tester.tap(tabNamed('Shop'));
    await settle(tester);
    expect(find.byType(ProductDetailPage), findsNothing);
    expect(find.byType(TopsPage), findsNothing);
    expect(find.byType(CategoryListWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('double tapping Place Order saves one order', (tester) async {
    final gate = Completer<void>();
    saved.beforeOrderSaves = () => gate.future;
    addToCart(testItem());
    await openApp(tester, const CheckoutPage());

    final fields = find.byType(TextFormField);
    for (var i = 0; i < fields.evaluate().length; i++) {
      await tester.enterText(fields.at(i), '012345678');
    }
    await settle(tester);
    final button = find.byType(ElevatedButton).last;
    await tester.ensureVisible(button);
    await settle(tester);
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    await tester.tap(button, warnIfMissed: false);
    gate.complete();
    await settle(tester);

    expect(saved.orderIds, hasLength(1));
    expect(cart, isEmpty);
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('cart and checkout show the same total and chosen size',
      (tester) async {
    addToCart(testItem(size: 'L', quantity: 3)); // 3 x $30, plus 20% tax
    for (final page in const [CartPage(), CheckoutPage()]) {
      await openApp(tester, page);
      expect(find.text(r'$90.00', skipOffstage: false), findsOneWidget);
      expect(find.text(r'$18.00', skipOffstage: false), findsOneWidget);
      expect(find.text(r'$108.00', skipOffstage: false), findsOneWidget);
      expect(find.text('Size L', skipOffstage: false), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('forgot password opens the reset form', (tester) async {
    await openApp(tester, const LoginPage());
    await tester.enterText(find.byType(TextField).first, 'me@example.com');
    await tester.tap(find.text('Forgot password?'));
    await settle(tester);
    expect(find.text('Reset password'), findsOneWidget);
    expect(find.text('me@example.com'), findsNWidgets(2));
  });

  testWidgets('reset form checks the email, reports failure, then confirms',
      (tester) async {
    final sent = <String>[];
    var fail = true;
    await openApp(
      tester,
      Scaffold(
        body: ResetPasswordDialog(onSend: (email) async {
          if (fail) throw Exception('offline');
          sent.add(email);
        }),
      ),
    );
    await tester.tap(find.text('Send link'));
    await settle(tester);
    expect(find.text('Enter your email address'), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' me@example.com ');
    await tester.tap(find.text('Send link'));
    await settle(tester);
    expect(find.textContaining("Couldn't send"), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Send link'));
    await settle(tester);
    expect(sent, ['me@example.com']);
    expect(find.text('Check your email'), findsOneWidget);
  });

  test('theme colours are readable (contrast of at least 4.5)', () {
    double contrast(Color a, Color b) {
      final l = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (l[1] + 0.05) / (l[0] + 0.05);
    }

    for (final background in [Colors.white, AppColors.background]) {
      for (final text in [
        AppColors.accent,
        AppColors.text,
        AppColors.textMuted,
        AppColors.error,
        AppColors.success,
      ]) {
        expect(contrast(text, background), greaterThanOrEqualTo(4.5),
            reason: '$text on $background');
      }
    }
  });

  testWidgets('every product card opens a page for that same product',
      (tester) async {
    final products = [...ProductData.products, ...ProductGridData.products];
    for (final page in const [
      TopsPage(),
      DressPage(),
      SkirtsPage(),
      BagsPage(),
    ]) {
      await openApp(tester, page);
      products.addAll(tester
          .widgetList<ProductCardWidget>(find.byType(ProductCardWidget))
          .map((card) => card.product));
      await tester.pumpWidget(const SizedBox());
    }
    expect(products.length, greaterThan(30));
    expect(products.map((p) => p.id).toSet(), hasLength(products.length));

    for (final p in products) {
      final data = ProductCatalog.getById(p.id);
      expect(
        [data['name'], data['price'], data['images'].first],
        [p.name, p.price, p.coverImage],
        reason: p.id,
      );
      await openApp(tester, ProductDetailPage(productId: p.id));
      expect(tester.takeException(), isNull, reason: p.id);
      expect(find.text(p.name), findsWidgets, reason: p.id);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('several photos can be swiped', (tester) async {
    await openApp(
      tester,
      const ImageGallery(images: [
        'assets/images/top1.webp',
        'assets/images/top2.jpg',
      ]),
    );
    expect(find.bySemanticsLabel('Photo 1 of 2'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await settle(tester);
    expect(find.bySemanticsLabel('Photo 2 of 2'), findsOneWidget);
  });

  test('more products per row on wider screens', () {
    expect([390.0, 700.0, 1160.0].map(productColumns), [2, 3, 4]);
  });
}
