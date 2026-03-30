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
  static const String pointKey = 'points';
  static const String snakeHighScoreKey = 'snake_high_score'; // ✅ HIGH SCORE SNAKE
  static const String wheelHighScoreKey = 'wheel_high_score'; // ✅ HIGH SCORE WHEEL (opsional)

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

  static Future<void> saveReviews(
      int productId, List<Review> reviews) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = reviews.map((r) => jsonEncode(r.toMap())).toList();
    await prefs.setStringList(reviewKey(productId), jsonList);
  }

  static Future<List<Review>> getReviews(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(reviewKey(productId));

    if (jsonList == null) return [];

    return jsonList
        .map((jsonStr) => Review.fromMap(jsonDecode(jsonStr)))
        .toList();
  }

  // =================== REVIEW LOGIC ===================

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

  static Future<Review?> getUserReview(int productId) async {
    final reviews = await getReviews(productId);

    try {
      return reviews.firstWhere((r) => r.username == 'Kamu');
    } catch (e) {
      return null;
    }
  }

  static Future<void> addOrUpdateReview(
      int productId, Review newReview) async {
    final reviews = await getReviews(productId);

    final index =
        reviews.indexWhere((r) => r.username == 'Kamu');

    if (index != -1) {
      reviews[index] = newReview;
    } else {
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

  // =================== FARIS POINT ===================

  // Ambil poin
  static Future<int> getPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(pointKey) ?? 1000; // default awal 1000 poin
  }

  // Set poin
  static Future<void> setPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(pointKey, points);
  }

  // Tambah poin
  static Future<void> addPoints(int amount) async {
    final current = await getPoints();
    await setPoints(current + amount);
  }

  // Kurangi poin
  static Future<void> subtractPoints(int amount) async {
    final current = await getPoints();
    final newPoints = (current - amount).clamp(0, current);
    await setPoints(newPoints);
  }

  // =================== SNAKE GAME HIGH SCORE ===================

  /// Mendapatkan high score game ular
  static Future<int> getSnakeHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(snakeHighScoreKey) ?? 0;
  }

  /// Menyimpan high score game ular
  static Future<void> setSnakeHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHighScore = await getSnakeHighScore();
    
    // Hanya simpan jika score baru lebih besar
    if (score > currentHighScore) {
      await prefs.setInt(snakeHighScoreKey, score);
    }
  }

  /// Reset high score game ular (opsional, untuk testing)
  static Future<void> resetSnakeHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(snakeHighScoreKey);
  }

  // =================== SPIN WHEEL HIGH SCORE (Opsional) ===================

  /// Mendapatkan high score spin wheel
  static Future<int> getWheelHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(wheelHighScoreKey) ?? 0;
  }

  /// Menyimpan high score spin wheel
  static Future<void> setWheelHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHighScore = await getWheelHighScore();
    
    // Hanya simpan jika score baru lebih besar
    if (score > currentHighScore) {
      await prefs.setInt(wheelHighScoreKey, score);
    }
  }

  /// Reset high score spin wheel (opsional, untuk testing)
  static Future<void> resetWheelHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(wheelHighScoreKey);
  }
}