import 'package:flutter/foundation.dart';

class CartItem {
  final int id;
  final String title;
  final int price;
  int quantity;

  CartItem({required this.id, required this.title, required this.price, this.quantity = 1});
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  /// Total quantity of items in the cart
  int get totalQty => _items.fold<int>(0, (s, e) => s + e.quantity);

  void add(CartItem item) {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _items[idx].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void remove(int id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  int get total => _items.fold(0, (s, e) => s + e.price * e.quantity);

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
