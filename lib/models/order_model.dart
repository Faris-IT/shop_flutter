import 'cart_item_model.dart';

class Order {
  final int id; // unik
  final List<CartItem> items;
  final double total;
  final String address;
  final String shippingMethod;
  final String paymentMethod;
  final String status; // contoh: "Diproses", "Dikirim", "Selesai"
  final DateTime createdAt;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.address,
    required this.shippingMethod,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  // --------------------- Konversi ke Map ---------------------
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'address': address,
      'shippingMethod': shippingMethod,
      'paymentMethod': paymentMethod,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // --------------------- Buat dari Map ---------------------
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      items: List<CartItem>.from(
          (map['items'] as List).map((e) => CartItem.fromMap(e))),
      total: map['total'],
      address: map['address'],
      shippingMethod: map['shippingMethod'],
      paymentMethod: map['paymentMethod'],
      status: map['status'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // --------------------- Salin dengan perubahan ---------------------
  Order copyWith({
    int? id,
    List<CartItem>? items,
    double? total,
    String? address,
    String? shippingMethod,
    String? paymentMethod,
    String? status,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      items: items ?? this.items,
      total: total ?? this.total,
      address: address ?? this.address,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}