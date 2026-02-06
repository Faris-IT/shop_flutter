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
}
