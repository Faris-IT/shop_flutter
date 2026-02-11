import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';

class LocalStorageService {
  static const String cartKey = 'cart';
  static const String orderKey = 'orders';
  static const String wishlistKey = 'wishlist';
  static const String favoriteKey = 'favorite';

  // =================== CART ===================

  static Future<void> saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(cartKey, jsonList);
  }

  static Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(cartKey) ?? [];

    return jsonList
        .map((jsonStr) => CartItem.fromMap(jsonDecode(jsonStr)))
        .toList();
  }

  static Future<void> removeItem(int index) async {
    final cart = await getCart();
    if (index >= 0 && index < cart.length) {
      cart.removeAt(index);
      await saveCart(cart);
    }
  }

  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cartKey);
  }

  // =================== ORDER ===================

  static Future<void> saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = orders.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(orderKey, jsonList);
  }

  static Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(orderKey) ?? [];

    return jsonList
        .map((jsonStr) => Order.fromMap(jsonDecode(jsonStr)))
        .toList();
  }

  static Future<void> addOrder(Order order) async {
    final orders = await getOrders();
    orders.add(order);
    await saveOrders(orders);
  }

  static Future<void> clearOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(orderKey);
  }

  // =================== WISHLIST ===================

  static Future<List<Product>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(wishlistKey) ?? [];

    return jsonList
        .map((e) => Product.fromMap(jsonDecode(e)))
        .toList();
  }

  static Future<void> toggleWishlist(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWishlist();

    final exists = list.any((p) => p.id == product.id);

    if (exists) {
      list.removeWhere((p) => p.id == product.id);
    } else {
      list.add(product);
    }

    final jsonList = list.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(wishlistKey, jsonList);
  }

  static Future<bool> isInWishlist(int productId) async {
    final list = await getWishlist();
    return list.any((p) => p.id == productId);
  }

  // =================== FAVORITE ===================

  static Future<List<Product>> getFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(favoriteKey) ?? [];

    return jsonList
        .map((e) => Product.fromMap(jsonDecode(e)))
        .toList();
  }

  static Future<void> toggleFavorite(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getFavorite();

    final exists = list.any((p) => p.id == product.id);

    if (exists) {
      list.removeWhere((p) => p.id == product.id);
    } else {
      list.add(product);
    }

    final jsonList = list.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(favoriteKey, jsonList);
  }

  static Future<bool> isInFavorite(int productId) async {
    final list = await getFavorite();
    return list.any((p) => p.id == productId);
  }
}
