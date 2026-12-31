import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:women_cloth_shop/components/app_image.dart';
import 'package:women_cloth_shop/models/cart_store.dart';
import 'package:women_cloth_shop/services/firestore_service.dart';

import 'fake_firestore.dart';

void main() {
  late FakeFirestore saved;

  setUp(() {
    resetCartCache();
    firestoreService = saved = FakeFirestore();
  });

  test('two sizes of one product are saved separately', () {
    final m = testItem(), l = testItem(size: 'L', quantity: 2);
    addToCart(m);
    addToCart(l);
    expect(saved.cartQuantities, {m.docId: 1, l.docId: 2});

    removeFromCart(l.id, l.color, l.size);
    expect(saved.cartQuantities, {m.docId: 1});
  });

  test('adding more of an item saves the total quantity', () {
    addToCart(testItem());
    addToCart(testItem(quantity: 3));
    expect(cart.single.quantity, 4);
    expect(saved.cartQuantities.values, [4]);
  });

  test('changing the quantity is saved and never goes below 1', () {
    addToCart(testItem());
    setCartQuantity(cart.single, 5);
    expect(saved.cartQuantities.values, [5]);
    setCartQuantity(cart.single, 0);
    expect(cart.single.quantity, 5);
  });

  test('clearing removes saved items; logging out keeps them', () {
    addToCart(testItem());
    resetCartCache();
    expect(cart, isEmpty);
    expect(saved.cartQuantities, hasLength(1));

    addToCart(testItem());
    clearCart();
    expect(saved.cartQuantities, isEmpty);
  });

  test('every image used in the code exists', () {
    final pattern = RegExp(r'''["'](\S*assets/[^"'\s]+\.\w+)["']''');
    final missing = <String>{};
    var count = 0;
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('app_image.dart')) continue;
      for (final match in pattern.allMatches(file.readAsStringSync())) {
        count++;
        if (!File(match[1]!).existsSync()) missing.add(match[1]!);
      }
    }
    expect(count, greaterThan(50));
    expect(missing, isEmpty);
  });

  test('image paths saved by older versions still resolve', () {
    for (final old in [
      '../../assets/images/top1.webp',
      'assets/images/dress2.png',
      'assets/tops/top3.jpg',
    ]) {
      expect(File(resolveImagePath(old)).existsSync(), isTrue, reason: old);
    }
  });
}
