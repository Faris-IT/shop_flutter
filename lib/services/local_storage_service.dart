import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

class LocalStorageService {
  static const String cartKey = 'cart';
  static const String orderKey = 'orders';
  static const String wishlistKey = 'wishlist';
  static const String voucherKey = 'voucher_status';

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

  static Future<void> addToCart(Product product, int quantity) async {
    final cart = await getCart();
    final index = cart.indexWhere((e) => e.product.id == product.id);

    if (index != -1) {
      cart[index].quantity += quantity;
    } else {
      cart.add(CartItem(product: product, quantity: quantity));
    }

    await saveCart(cart);
  }

  static Future<void> updateQuantity(int index, int quantity) async {
    final cart = await getCart();
    if (index >= 0 && index < cart.length) {
      cart[index].quantity = quantity;
      await saveCart(cart);
    }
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

  static Future<void> saveWishlist(List<Product> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(wishlistKey, jsonList);
  }

  static Future<List<Product>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(wishlistKey) ?? [];

    return jsonList.map((e) => Product.fromMap(jsonDecode(e))).toList();
  }

  static Future<void> toggleWishlist(Product product) async {
    final list = await getWishlist();
    final index = list.indexWhere((p) => p.id == product.id);

    if (index != -1) {
      list.removeAt(index);
    } else {
      list.add(product);
    }

    await saveWishlist(list);
  }

  static Future<bool> isInWishlist(int productId) async {
    final list = await getWishlist();
    return list.any((p) => p.id == productId);
  }

  static Future<void> removeFromWishlist(int productId) async {
    final list = await getWishlist();
    list.removeWhere((p) => p.id == productId);
    await saveWishlist(list);
  }

  static Future<void> clearWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(wishlistKey);
  }

  // =================== REVIEW ===================

  static String reviewKey(int productId) => 'reviews_$productId';

  // simpan semua review
  static Future<void> saveReviews(
      int productId, List<Review> reviews) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = reviews.map((r) => jsonEncode(r.toMap())).toList();
    await prefs.setStringList(reviewKey(productId), jsonList);
  }

  // ambil semua review
  static Future<List<Review>> getReviews(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(reviewKey(productId));

    if (jsonList == null) return [];

    return jsonList
        .map((jsonStr) => Review.fromMap(jsonDecode(jsonStr)))
        .toList();
  }

  // =================== REVIEW LOGIC ===================

  // cek apakah user sudah pernah beli produk ini
  static Future<bool> hasPurchased(int productId) async {
    final orders = await getOrders();

    for (var order in orders) {
      for (var item in order.items) {
        if (item.product.id == productId) {
          return true;
        }
      }
    }
    return false;
  }

  // cek apakah user sudah review
  static Future<Review?> getUserReview(int productId) async {
    final reviews = await getReviews(productId);

    try {
      return reviews.firstWhere((r) => r.username == 'Kamu');
    } catch (e) {
      return null;
    }
  }

  // tambah atau edit review
  static Future<void> addOrUpdateReview(
      int productId, Review newReview) async {
    final reviews = await getReviews(productId);

    final index =
        reviews.indexWhere((r) => r.username == 'Kamu');

    if (index != -1) {
      // EDIT
      reviews[index] = newReview;
    } else {
      // TAMBAH
      reviews.insert(0, newReview);
    }

    await saveReviews(productId, reviews);
  }

  // =================== VOUCHER ===================

  static Future<Map<String, bool>> getVoucherStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(voucherKey);

    if (data == null) return {};

    final decoded = jsonDecode(data);
    return Map<String, bool>.from(decoded);
  }

  static Future<void> useVoucher(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final status = await getVoucherStatus();

    status[id] = false;

    await prefs.setString(voucherKey, jsonEncode(status));
  }

  static Future<void> resetVoucher() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(voucherKey);
  }
}