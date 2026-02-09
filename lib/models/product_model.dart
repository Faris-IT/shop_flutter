class Product {
  final int id;
  final String name;
  final double price;
  final String description;
  final int stock;
  final double rating;
  final String category;
  final List<String> images;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.stock,
    required this.rating,
    required this.category,
    required this.images,
  });

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'stock': stock,
      'rating': rating,
      'category': category,
      'images': images,
    };
  }

  // ================= FROM MAP =================
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: (map['price'] as num).toDouble(),
      description: map['description'],
      stock: map['stock'],
      rating: (map['rating'] as num).toDouble(),
      category: map['category'],
      images: List<String>.from(map['images']),
    );
  }
}
