import 'review_model.dart';

class Product {
  final int id;
  final String name;
  final double price;
  final String description;
  final int stock;
  final String category;
  final List<String> images;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.stock,
    required this.category,
    required this.images,
    required this.reviews,
  });

  // ================= AUTO RATING =================
  double get rating {
    if (reviews.isEmpty) return 0;
    return reviews
            .map((r) => r.rating)
            .reduce((a, b) => a + b) /
        reviews.length;
  }

  // ================= TO MAP =================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'stock': stock,
      'category': category,
      'images': images,
      'reviews': reviews.map((r) => r.toMap()).toList(),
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
      category: map['category'],
      images: List<String>.from(map['images']),
      reviews: map['reviews'] != null
          ? List<Review>.from(
              map['reviews'].map((r) => Review.fromMap(r)),
            )
          : [],
    );
  }
}