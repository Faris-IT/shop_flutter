import '../models/product_model.dart';

final List<Product> productList = [
  Product(
    id: 1,
    name: 'Laptop Gaming',
    price: 12000000,
    description: 'Laptop gaming dengan performa tinggi dan desain stylish.',
    stock: 10,
    rating: 4.5,
    category: 'Elektronik',
    images: [
      'assets/images/laptop1.png',
      'assets/images/laptop2.png',
    ],
  ),
  Product(
    id: 2,
    name: 'Sepatu Sneakers',
    price: 350000,
    description: 'Sepatu sneakers nyaman untuk kegiatan sehari-hari.',
    stock: 25,
    rating: 4.3,
    category: 'Fashion',
    images: [
      'assets/images/sepatu1.png',
      'assets/images/sepatu2.png',
    ],
  ),
  Product(
    id: 3,
    name: 'Rice Cooker',
    price: 500000,
    description: 'Rice cooker praktis dengan fitur otomatis.',
    stock: 15,
    rating: 4.6,
    category: 'Rumah Tangga',
    images: [
      'assets/images/ricecooker.png',
    ],
  ),
];
