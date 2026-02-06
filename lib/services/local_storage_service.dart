import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

class LocalStorageService {
  static const String cartKey = 'cart';
  static const String orderKey = 'orders';

  // ------------------- SIMPAN KERANJANG -------------------
  static Future<void> saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(cartKey, jsonList);
  }

  // ------------------- AMBIL KERANJANG -------------------
  static Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(cartKey) ?? [];

    return jsonList
        .map((jsonStr) => CartItem.fromMap(jsonDecode(jsonStr)))
        .toList();
  }

  // ------------------- HAPUS ITEM DARI KERANJANG -------------------
  static Future<void> removeItem(int index) async {
    final cart = await getCart();
    if (index >= 0 && index < cart.length) {
      cart.removeAt(index);
      await saveCart(cart);
    }
  }

  // ------------------- CLEAR KERANJANG -------------------
  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cartKey);
  }

  // ------------------- SIMPAN PESANAN -------------------
  static Future<void> saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = orders.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(orderKey, jsonList);
  }

  // ------------------- AMBIL PESANAN -------------------
  static Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(orderKey) ?? [];

    return jsonList.map((jsonStr) => Order.fromMap(jsonDecode(jsonStr))).toList();
  }

  // ------------------- TAMBAH PESANAN BARU -------------------
  static Future<void> addOrder(Order order) async {
    final orders = await getOrders();
    orders.add(order);
    await saveOrders(orders);
  }

  // ------------------- HAPUS SEMUA PESANAN -------------------
  static Future<void> clearOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(orderKey);
  }

  
}
