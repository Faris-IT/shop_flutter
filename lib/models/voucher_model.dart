class Voucher {
  final String id;
  final String title;
  final double discount;
  bool available; // <- ini wajib ditambahkan

  Voucher({
    required this.id,
    required this.title,
    required this.discount,
    this.available = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'discount': discount,
      'available': available,
    };
  }

  factory Voucher.fromMap(Map<String, dynamic> map) {
    return Voucher(
      id: map['id'],
      title: map['title'],
      discount: map['discount'],
      available: map['available'] ?? true,
    );
  }
}