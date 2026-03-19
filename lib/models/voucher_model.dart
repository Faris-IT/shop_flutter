class Voucher {
  final String id;
  final String title;
  final double discount;
  final double minPurchase; // ✅ tambahan
  bool available;

  Voucher({
    required this.id,
    required this.title,
    required this.discount,
    required this.minPurchase, // ✅ wajib
    this.available = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'discount': discount,
      'minPurchase': minPurchase, // ✅ simpan
      'available': available,
    };
  }

  factory Voucher.fromMap(Map<String, dynamic> map) {
    return Voucher(
      id: map['id'],
      title: map['title'],
      discount: (map['discount'] as num).toDouble(),
      minPurchase: (map['minPurchase'] ?? 0).toDouble(), // ✅ aman untuk data lama
      available: map['available'] ?? true,
    );
  }
}