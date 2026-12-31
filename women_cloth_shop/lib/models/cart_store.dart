import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';
import '../services/messenger.dart';

class CartItem {
  final String id;
  final String title;
  final String price;
  final String image;
  final String color;
  final String size;

  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    required this.color,
    required this.size,
    this.quantity = 1,
  });

  /// Firestore document id: each colour and size is its own cart line.
  String get docId => Uri.encodeComponent('${id}__${color}__$size');

  /// What the customer picked, e.g. "Size M · Beige".
  String get optionsLabel => [
        size.toLowerCase() == 'one size' ? size : 'Size $size',
        if (color.isNotEmpty && color != 'Default') color,
      ].join(' · ');

  bool isVariant(String id, String color, String size) =>
      this.id == id && this.color == color && this.size == size;
}

/// In-memory cart (local cache). Changes are synced to Firestore.
final List<CartItem> cart = <CartItem>[];

/// Share of the subtotal added as tax.
const double taxRate = 0.2;

double get cartSubtotal => cart.fold(0, (sum, item) {
      final price =
          double.tryParse(item.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      return sum + price * item.quantity;
    });

double get cartTax => cartSubtotal * taxRate;

double get cartTotal => cartSubtotal + cartTax;

/// Notifies every listening widget when the cart changes.
final ValueNotifier<int> cartChanges = ValueNotifier<int>(0);

const _saveFailed = "Couldn't save your bag. Check your connection.";

void _changed() => cartChanges.value++;

void _save(CartItem item, {bool isNew = false}) {
  saveInBackground(
    () => firestoreService.saveCartItem(item, isNew: isNew),
    failureMessage: _saveFailed,
  );
}

/// Load cart from Firestore into local cache
Future<void> loadCartFromFirestore() async {
  final items = await firestoreService.loadCartFromFirestore();
  cart
    ..clear()
    ..addAll(items);
  _changed();
}

/// Add item to cart (local + Firestore)
void addToCart(CartItem item) {
  final existing =
      cart.indexWhere((c) => c.isVariant(item.id, item.color, item.size));

  if (existing >= 0) {
    cart[existing].quantity += item.quantity;
    _save(cart[existing]);
  } else {
    cart.insert(0, item);
    _save(item, isNew: true);
  }
  _changed();
}

/// Set the quantity of a cart line (local + Firestore)
void setCartQuantity(CartItem item, int quantity) {
  if (quantity < 1) return;
  item.quantity = quantity;
  _save(item);
  _changed();
}

/// Remove specific variant (local + Firestore)
void removeFromCart(String id, String color, String size) {
  final index = cart.indexWhere((c) => c.isVariant(id, color, size));
  if (index < 0) return;
  final item = cart.removeAt(index);

  saveInBackground(
    () => firestoreService.removeCartItems([item]),
    failureMessage: _saveFailed,
  );
  _changed();
}

/// Clear cart (local + Firestore)
void clearCart() {
  final items = List.of(cart);
  cart.clear();
  saveInBackground(
    () => firestoreService.removeCartItems(items),
    failureMessage: _saveFailed,
  );
  _changed();
}

/// Forget the cart on this device only, e.g. on logout.
void resetCartCache() {
  cart.clear();
  _changed();
}
