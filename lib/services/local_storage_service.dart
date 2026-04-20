import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const String voucherKey = 'voucher_status';
  static const String snakeHighScoreKey = 'snake_high_score';
  static const String wheelHighScoreKey = 'wheel_high_score';

  // =================== USER LIST ===================
  static const String userKey = 'users';
  static const String currentUserKey = 'current_user_id';

  // =================== USER MANAGEMENT ===================
  
  /// 📦 STEP 2 — SIMPAN USER LIST
  static Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = users.map((u) => jsonEncode(u.toMap())).toList();
    await prefs.setStringList(userKey, jsonList);
  }

  /// 📦 STEP 3 — AMBIL USER LIST
  static Future<List<UserModel>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(userKey);

    if (jsonList == null) return [];

    return jsonList
        .map((e) => UserModel.fromMap(jsonDecode(e)))
        .toList();
  }

  /// 📦 STEP 4 — TAMBAH USER (REGISTER)
  static Future<void> addUser(UserModel user) async {
    final users = await getUsers();
    users.add(user);
    await saveUsers(users);
  }

  /// 📦 STEP 5 — CEK USERNAME
  static Future<bool> isUsernameExist(String username) async {
    final users = await getUsers();
    return users.any((u) => u.username == username);
  }

  /// 📦 STEP 6 — LOGIN SYSTEM
  static Future<UserModel?> login(String username, String password) async {
    final users = await getUsers();

    try {
      return users.firstWhere(
        (u) => u.username == username && u.password == password,
      );
    } catch (e) {
      return null;
    }
  }

  // =================== CURRENT USER ===================

  /// Ambil user aktif
  static Future<String> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(currentUserKey) ?? '';
  }

  /// Set user aktif
  static Future<void> setCurrentUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(currentUserKey, userId);
  }

  /// Logout user
  static Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(currentUserKey);
  }

  /// Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(currentUserKey);
    return userId != null && userId.isNotEmpty;
  }

  /// Ambil username user yang login
  static Future<String> getUsername() async {
    final userId = await getCurrentUserId();
    if (userId.isEmpty) return 'Guest';
    
    final users = await getUsers();
    final user = users.firstWhere(
      (u) => u.id == userId,
      orElse: () => UserModel(id: '', username: 'Guest', password: '', isSeller: false),
    );
    return user.username;
  }

  // =================== MAIN ADDRESS (PER USER) ===================

  /// 🔑 key dinamis berdasarkan user
  static Future<String> _addressKey() async {
    final userId = await getCurrentUserId();
    return 'main_address_$userId';
  }

  /// Simpan alamat utama
  static Future<void> setMainAddress(Map<String, dynamic> address) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _addressKey();

    await prefs.setString(key, jsonEncode(address));
  }

  /// Ambil alamat utama
  static Future<Map<String, dynamic>> getMainAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _addressKey();

    final data = prefs.getString(key);

    if (data == null) {
      return {
        "address": "Belum diatur",
        "lat": 0.0,
        "lng": 0.0,
      };
    }

    return Map<String, dynamic>.from(jsonDecode(data));
  }

  /// Reset alamat (opsional)
  static Future<void> clearMainAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _addressKey();
    await prefs.remove(key);
  }

  // =================== USER HELPER (LEGACY) ===================

  static Future<String> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(currentUserKey);
    return userId ?? 'guest';
  }

  static String _key(String base, String userId) => '${base}_$userId';

  // Keys untuk legacy
  static const String currentUserIdKey = 'current_user_id';
  static const String usernameKey = 'username';

  /// Simpan user yang sedang login (legacy - untuk kompatibilitas)
  static Future<void> setCurrentUserLegacy(String userId, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(currentUserIdKey, userId);
    await prefs.setString(usernameKey, username);
    await setCurrentUser(userId);
  }

  /// Hapus user yang sedang login (logout) legacy
  static Future<void> clearCurrentUserLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(currentUserIdKey);
    await prefs.remove(usernameKey);
    await clearCurrentUser();
  }

  // =================== CART ===================

  static Future<void> saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(_key('cart', userId), jsonList);
  }

  static Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = prefs.getStringList(_key('cart', userId)) ?? [];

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
    final userId = await _getUserId();
    await prefs.remove(_key('cart', userId));
  }

  // =================== ORDER ===================

  static Future<void> saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = orders.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(_key('orders', userId), jsonList);
  }

  static Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = prefs.getStringList(_key('orders', userId)) ?? [];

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
    final userId = await _getUserId();
    await prefs.remove(_key('orders', userId));
  }

  // =================== WISHLIST ===================

  static Future<void> saveWishlist(List<Product> items) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList(_key('wishlist', userId), jsonList);
  }

  static Future<List<Product>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    final jsonList = prefs.getStringList(_key('wishlist', userId)) ?? [];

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
    final userId = await _getUserId();
    await prefs.remove(_key('wishlist', userId));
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

  // 🔥 UPDATE hasPurchased() - WAJIB filter berdasarkan userId
  static Future<bool> hasPurchased(int productId) async {
    final orders = await getOrders();
    final userId = await getCurrentUserId();

    if (userId.isEmpty) return false;

    for (var order in orders) {
      // ✅ pastikan order milik user ini
      if (order.userId != userId) continue;

      for (var item in order.items) {
        if (item.product.id == productId) {
          return true;
        }
      }
    }
    return false;
  }

  // 🔥 Ganti getUserReview - berdasarkan userId
  static Future<Review?> getUserReview(int productId) async {
    final reviews = await getReviews(productId);
    final userId = await getCurrentUserId();

    if (userId.isEmpty) return null;

    try {
      return reviews.firstWhere((r) => r.userId == userId);
    } catch (e) {
      return null;
    }
  }

  // 🔥 Ganti addOrUpdateReview - berdasarkan userId
  static Future<void> addOrUpdateReview(
      int productId, Review newReview) async {
    final reviews = await getReviews(productId);
    final userId = await getCurrentUserId();

    final index = reviews.indexWhere((r) => r.userId == userId);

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

    return Map<String, bool>.from(jsonDecode(data));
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

  static Future<int> getPoints() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    return prefs.getInt(_key('points', userId)) ?? 1000;
  }

  static Future<void> setPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = await _getUserId();

    await prefs.setInt(_key('points', userId), points);
  }

  static Future<void> addPoints(int amount) async {
    final current = await getPoints();
    await setPoints(current + amount);
  }

  static Future<void> subtractPoints(int amount) async {
    final current = await getPoints();
    final newPoints = (current - amount).clamp(0, current);
    await setPoints(newPoints);
  }

  // =================== GAME (GLOBAL) ===================

  static Future<int> getSnakeHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(snakeHighScoreKey) ?? 0;
  }

  static Future<void> setSnakeHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getSnakeHighScore();

    if (score > current) {
      await prefs.setInt(snakeHighScoreKey, score);
    }
  }

  static Future<int> getWheelHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(wheelHighScoreKey) ?? 0;
  }

  static Future<void> setWheelHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getWheelHighScore();

    if (score > current) {
      await prefs.setInt(wheelHighScoreKey, score);
    }
  }
}