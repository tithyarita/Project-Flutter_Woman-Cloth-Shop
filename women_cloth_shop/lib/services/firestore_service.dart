import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/cart_store.dart';
import '../models/wishlist_store.dart';
import '../models/order.dart';

/// Shared by the cart, wishlist and order stores. Tests swap in a fake.
FirestoreService firestoreService = FirestoreService();

class FirestoreService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userCollection(String name) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    return _firestore.collection('users').doc(uid).collection(name);
  }

  // ─────────────── CART ───────────────

  CollectionReference<Map<String, dynamic>> get _cartRef =>
      _userCollection('cart');

  Map<String, dynamic> _cartData(CartItem item) => {
        'id': item.id,
        'title': item.title,
        'price': item.price,
        'image': item.image,
        'color': item.color,
        'size': item.size,
        'quantity': item.quantity,
      };

  Future<void> saveCartItem(CartItem item, {bool isNew = false}) async {
    await _cartRef.doc(item.docId).set({
      ..._cartData(item),
      if (isNew) 'addedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeCartItems(List<CartItem> items) async {
    if (items.isEmpty) return;
    final ref = _cartRef;
    final batch = _firestore.batch();
    for (final item in items) {
      batch.delete(ref.doc(item.docId));
    }
    await batch.commit();
  }

  Future<List<CartItem>> loadCartFromFirestore() async {
    final snap = await _cartRef.orderBy('addedAt', descending: true).get();
    final existingIds = snap.docs.map((doc) => doc.id).toSet();
    final batch = _firestore.batch();
    var needsMigration = false;
    final items = <CartItem>[];

    for (final doc in snap.docs) {
      final data = doc.data();
      final item = CartItem(
        id: data['id'] ?? '',
        title: data['title'] ?? '',
        price: data['price'] ?? '',
        image: data['image'] ?? '',
        color: data['color'] ?? '',
        size: data['size'] ?? '',
        quantity: data['quantity'] ?? 1,
      );

      // Carts used to be stored by product id alone, so sizes and colours
      // overwrote each other. Move those lines to their own document.
      if (doc.id != item.docId) {
        needsMigration = true;
        batch.delete(doc.reference);
        if (existingIds.contains(item.docId)) continue;
        batch.set(_cartRef.doc(item.docId), {
          ..._cartData(item),
          'addedAt': data['addedAt'],
        });
      }
      items.add(item);
    }

    if (needsMigration) {
      // Not awaited: the cart is usable now, and this is retried next load.
      unawaited(batch.commit().catchError(
          (Object e) => debugPrint('Cart migration failed: $e')));
    }
    return items;
  }

  // ─────────────── WISHLIST ───────────────

  CollectionReference<Map<String, dynamic>> get _wishlistRef =>
      _userCollection('wishlist');

  Future<void> addToWishlistFirestore(WishlistItem item) async {
    await _wishlistRef.doc(item.id).set({
      'id': item.id,
      'title': item.title,
      'price': item.price,
      'image': item.image,
      'tag': item.tag,
      'addedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeFromWishlistFirestore(String id) async {
    await _wishlistRef.doc(id).delete();
  }

  Future<void> clearWishlistFirestore() async {
    final snap = await _wishlistRef.get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  Future<List<WishlistItem>> loadWishlistFromFirestore() async {
    final snap =
        await _wishlistRef.orderBy('addedAt', descending: true).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      return WishlistItem(
        id: data['id'] ?? '',
        title: data['title'] ?? '',
        price: data['price'] ?? '',
        image: data['image'] ?? '',
        tag: data['tag'] ?? '',
      );
    }).toList();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get wishlistStream =>
      _wishlistRef.orderBy('addedAt', descending: true).snapshots();

  // ─────────────── ORDERS ───────────────

  CollectionReference<Map<String, dynamic>> get _ordersRef =>
      _userCollection('orders');

  Future<void> saveOrderToFirestore(Order order) async {
    await _ordersRef.doc(order.id).set({
      'id': order.id,
      'totalPrice': order.totalPrice,
      'date': order.date.toIso8601String(),
      'status': order.status.name,
      'items': order.items
          .map((item) => {
                'id': item.id,
                'title': item.title,
                'price': item.price,
                'image': item.image,
                'color': item.color,
                'size': item.size,
                'quantity': item.quantity,
              })
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Order>> loadOrdersFromFirestore() async {
    final snap = await _ordersRef.orderBy('createdAt', descending: true).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final items = (data['items'] as List<dynamic>).map((itemData) {
        final item = itemData as Map<String, dynamic>;
        return CartItem(
          id: item['id'] ?? '',
          title: item['title'] ?? '',
          price: item['price'] ?? '',
          image: item['image'] ?? '',
          color: item['color'] ?? '',
          size: item['size'] ?? '',
          quantity: item['quantity'] ?? 1,
        );
      }).toList();

      return Order(
        id: data['id'] ?? '',
        items: items,
        totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
        date: DateTime.tryParse(data['date'] ?? '') ?? DateTime.now(),
        status: _parseStatus(data['status'] ?? 'pending'),
      );
    }).toList();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get ordersStream =>
      _ordersRef.orderBy('createdAt', descending: true).snapshots();

  OrderStatus _parseStatus(String status) {
    switch (status) {
      case 'processing':
        return OrderStatus.processing;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      default:
        return OrderStatus.pending;
    }
  }
}