import 'package:flutter/material.dart';

import '../model/color_image_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> items = [];

  void addItem(ColorImageModel product, int quantity) {
    for (var item in items) {
      if (item.product == product) {
        item.quantity += quantity;
        return;
      }
    }
    items.add(CartItem(product, quantity));
    notifyListeners();
  }

  void removeItem(ColorImageModel product) {
    items.removeWhere((item) => item.product == product);
    notifyListeners();
  }

  double calculateTotal() {
    double total = 0;
    for (var item in items) {
      total += double.parse(item.product.colorProductPrice!) * item.quantity;
    }
    return total;
  }
}

class CartItem {
  final ColorImageModel product;
  int quantity;

  CartItem(this.product, this.quantity);
}
