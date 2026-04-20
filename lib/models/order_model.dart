import 'cart_item_model.dart';

class Order {
  final int id; // unik
  final String userId; // ✅ TAMBAHAN: ID user yang melakukan order
  final List<CartItem> items;

  final double totalPrice; // 🔥 harga sebelum diskon
  final double discount;   // 🔥 jumlah potongan
  final double total;      // 🔥 harga akhir dibayar

  final String address;
  final String shippingMethod;
  final String paymentMethod;
  final String status;

  final String? voucherTitle; // 🔥 nama voucher (optional)
  final double? voucherDiscount; // 🔥 persen voucher (optional)
  final int usedPoints; // 🔥 jumlah Faris Poin yang dipakai

  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId, // ✅ WAJIB
    required this.items,
    required this.totalPrice,
    required this.discount,
    required this.total,
    required this.address,
    required this.shippingMethod,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.voucherTitle,
    this.voucherDiscount,
    this.usedPoints = 0, // default 0 jika tidak pakai poin
  });

  // --------------------- TO MAP ---------------------
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId, // ✅ TAMBAHAN
      'items': items.map((e) => e.toMap()).toList(),

      'totalPrice': totalPrice,
      'discount': discount,
      'total': total,

      'address': address,
      'shippingMethod': shippingMethod,
      'paymentMethod': paymentMethod,
      'status': status,

      'voucherTitle': voucherTitle,
      'voucherDiscount': voucherDiscount,
      'usedPoints': usedPoints,

      'createdAt': createdAt.toIso8601String(),
    };
  }

  // --------------------- FROM MAP ---------------------
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      userId: map['userId'] ?? '', // ✅ TAMBAHAN dengan fallback
      items: List<CartItem>.from(
        (map['items'] as List).map((e) => CartItem.fromMap(e)),
      ),

      totalPrice: (map['totalPrice'] ?? map['total']).toDouble(),
      discount: (map['discount'] ?? 0).toDouble(),
      total: map['total'].toDouble(),

      address: map['address'],
      shippingMethod: map['shippingMethod'],
      paymentMethod: map['paymentMethod'],
      status: map['status'],

      voucherTitle: map['voucherTitle'],
      voucherDiscount: map['voucherDiscount'] != null
          ? (map['voucherDiscount']).toDouble()
          : null,
      usedPoints: map['usedPoints'] ?? 0,

      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // --------------------- COPY WITH ---------------------
  Order copyWith({
    int? id,
    String? userId,
    List<CartItem>? items,
    double? totalPrice,
    double? discount,
    double? total,
    String? address,
    String? shippingMethod,
    String? paymentMethod,
    String? status,
    String? voucherTitle,
    double? voucherDiscount,
    int? usedPoints,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      address: address ?? this.address,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      voucherTitle: voucherTitle ?? this.voucherTitle,
      voucherDiscount: voucherDiscount ?? this.voucherDiscount,
      usedPoints: usedPoints ?? this.usedPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}