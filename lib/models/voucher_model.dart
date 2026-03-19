class Voucher {
  final String id;
  final String title;
  final double discount;
  final double minPurchase;
  final bool available;

  Voucher({
    required this.id,
    required this.title,
    required this.discount,
    required this.minPurchase,
    this.available = true,
  });

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'discount': discount,
      'minPurchase': minPurchase,
      'available': available,
    };
  }

  // ================= FROM MAP =================
  factory Voucher.fromMap(Map<String, dynamic> map) {
    return Voucher(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      discount: (map['discount'] is num)
          ? (map['discount'] as num).toDouble()
          : 0.0,
      minPurchase: (map['minPurchase'] is num)
          ? (map['minPurchase'] as num).toDouble()
          : 0.0,
      available: map['available'] ?? true,
    );
  }

  // ================= COPY WITH =================
  Voucher copyWith({
    String? id,
    String? title,
    double? discount,
    double? minPurchase,
    bool? available,
  }) {
    return Voucher(
      id: id ?? this.id,
      title: title ?? this.title,
      discount: discount ?? this.discount,
      minPurchase: minPurchase ?? this.minPurchase,
      available: available ?? this.available,
    );
  }
}