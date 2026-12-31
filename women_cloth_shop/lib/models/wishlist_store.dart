import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';
import '../services/messenger.dart';

class WishlistItem {
  final String id;
  final String title;
  final String price;
  final String image;
  final String tag;

  const WishlistItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    required this.tag,
  });
}

/// Local in-memory wishlist cache. Changes are synced to Firestore.
final List<WishlistItem> wishlist = <WishlistItem>[];

/// Notifies every listening widget when the wishlist changes.
final ValueNotifier<int> wishlistChanges = ValueNotifier<int>(0);

const _saveFailed = "Couldn't save your wishlist. Check your connection.";

void _changed() => wishlistChanges.value++;

/// Load wishlist from Firestore into local cache
Future<void> loadWishlistFromFirestore() async {
  final items = await firestoreService.loadWishlistFromFirestore();
  wishlist
    ..clear()
    ..addAll(items);
  _changed();
}

/// Add to wishlist (local + Firestore). Avoids duplicates by id.
void addToWishlist(WishlistItem item) {
  if (wishlist.any((w) => w.id == item.id)) return;
  wishlist.insert(0, item);
  saveInBackground(
    () => firestoreService.addToWishlistFirestore(item),
    failureMessage: _saveFailed,
  );
  _changed();
}

/// Remove from wishlist by id (local + Firestore)
void removeFromWishlistById(String id) {
  wishlist.removeWhere((w) => w.id == id);
  saveInBackground(
    () => firestoreService.removeFromWishlistFirestore(id),
    failureMessage: _saveFailed,
  );
  _changed();
}

/// Forget the wishlist on this device only, e.g. on logout.
void resetWishlistCache() {
  wishlist.clear();
  _changed();
}
