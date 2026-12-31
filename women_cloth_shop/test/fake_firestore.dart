import 'package:women_cloth_shop/models/cart_store.dart';
import 'package:women_cloth_shop/models/order.dart';
import 'package:women_cloth_shop/models/wishlist_store.dart';
import 'package:women_cloth_shop/services/firestore_service.dart';

/// Keeps "saved" data in memory, keyed the same way as Firestore documents.
class FakeFirestore extends FirestoreService {
  final Map<String, int> cartQuantities = {};
  final Set<String> wishlistIds = {};
  final List<String> orderIds = [];
  Future<void> Function()? beforeOrderSaves;

  @override
  Future<void> saveCartItem(CartItem item, {bool isNew = false}) async =>
      cartQuantities[item.docId] = item.quantity;

  @override
  Future<void> removeCartItems(List<CartItem> items) async {
    for (final item in items) {
      cartQuantities.remove(item.docId);
    }
  }

  @override
  Future<List<CartItem>> loadCartFromFirestore() async => List.of(cart);

  @override
  Future<void> addToWishlistFirestore(WishlistItem item) async =>
      wishlistIds.add(item.id);

  @override
  Future<void> removeFromWishlistFirestore(String id) async =>
      wishlistIds.remove(id);

  @override
  Future<List<WishlistItem>> loadWishlistFromFirestore() async =>
      List.of(wishlist);

  @override
  Future<void> saveOrderToFirestore(Order order) async {
    await beforeOrderSaves?.call();
    orderIds.add(order.id);
  }
}

CartItem testItem({String size = 'M', int quantity = 1}) => CartItem(
      id: 'product_001',
      title: 'Summer Dress',
      price: r'$30',
      image: 'assets/images/fashion1.jpg',
      color: 'Default',
      size: size,
      quantity: quantity,
    );
