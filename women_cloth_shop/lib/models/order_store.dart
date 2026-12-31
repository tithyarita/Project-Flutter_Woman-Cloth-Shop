import '../services/firestore_service.dart';
import 'order.dart';

List<Order> orderHistory = [];

/// Callback for when orders are loaded
typedef OrdersLoadedCallback = void Function(List<Order> orders);
OrdersLoadedCallback? onOrdersLoaded;

/// Save order to Firestore, then to the local cache once it has succeeded
Future<void> saveOrder(Order order) async {
  await firestoreService.saveOrderToFirestore(order);
  orderHistory.insert(0, order);
}

/// Load orders from Firestore into local cache
Future<void> loadOrdersFromFirestore() async {
  final orders = await firestoreService.loadOrdersFromFirestore();
  orderHistory.clear();
  orderHistory.addAll(orders);
  if (onOrdersLoaded != null) {
    onOrdersLoaded!(orderHistory);
  }
}

/// Forget orders on this device only, e.g. on logout.
void resetOrderCache() => orderHistory.clear();
