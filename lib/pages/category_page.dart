import 'package:flutter/material.dart';
import '../data/product_data.dart';
import 'product_detail_page.dart';

class CategoryPage extends StatelessWidget {
  final String? selectedCategory;

  const CategoryPage({super.key, this.selectedCategory});

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Hardware',
      'Peripheral',
      'Networking',
      'Software',
      'Aksesoris & Consumables',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedCategory ?? 'Kategori'),
      ),
      body: selectedCategory == null
          ? _buildCategoryList(context, categories)
          : _buildProductByCategory(context, selectedCategory!),
    );
  }

  // ================= LIST KATEGORI =================
  Widget _buildCategoryList(BuildContext context, List<String> categories) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (_, index) {
        final category = categories[index];
        return Card(
          child: ListTile(
            title: Text(category),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CategoryPage(selectedCategory: category),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ================= PRODUK PER KATEGORI =================
  Widget _buildProductByCategory(
      BuildContext context, String category) {
    final products = productList
        .where((p) => p.category == category)
        .toList();

    if (products.isEmpty) {
      return const Center(
        child: Text('Produk tidak tersedia'),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 3 / 4,
      ),
      itemBuilder: (_, index) {
        final product = products[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(product: product),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Image.asset(
                    product.images.first,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
