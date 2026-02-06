class Product {
  final int id;
  final String name;
  final double price;
  final String description;
  final int stock;
  final double rating;
  final List<String> images;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.stock,
    required this.rating,
    required this.images,
  });

  // Convert ke Map untuk simpan di shared_preferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'stock': stock,
      'rating': rating,
      'images': images,
    };
  }

  // Ambil dari Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      description: map['description'],
      stock: map['stock'],
      rating: map['rating'],
      images: List<String>.from(map['images']),
    );
  }
}
