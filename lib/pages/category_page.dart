import 'package:flutter/material.dart';
import '../data/product_data.dart';
import '../models/product_model.dart';
import 'product_detail_page.dart';

class CategoryPage extends StatefulWidget {
  final String? selectedCategory;

  const CategoryPage({super.key, this.selectedCategory});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> categories = [
    {'name': 'Komponen Komputer', 'icon': Icons.memory},
    {'name': 'Aksesoris Komputer', 'icon': Icons.mouse},
    {'name': 'Perangkat Output & Input', 'icon': Icons.desktop_windows},
    {'name': 'Jaringan & Internet', 'icon': Icons.router},
    {'name': 'Penyimpanan & Media', 'icon': Icons.sd_storage},
    {'name': 'Perlengkapan & Sparepart', 'icon': Icons.build},
    {'name': 'Gaming & Streaming', 'icon': Icons.videogame_asset},
    {'name': 'Software & Digital', 'icon': Icons.apps},
    {'name': 'Tools & Perawatan', 'icon': Icons.handyman},
  ];

  List<Map<String, dynamic>> filteredCategories = [];

  @override
  void initState() {
    super.initState();
    filteredCategories = categories;
    _searchController.addListener(_filterCategory);
  }

  void _filterCategory() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredCategories = categories
          .where((cat) =>
              cat['name'].toString().toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.selectedCategory ?? 'Kategori'),
      ),
      body: widget.selectedCategory == null
          ? _buildCategoryPage()
          : _buildProductByCategory(widget.selectedCategory!),
    );
  }

  // ================= HALAMAN KATEGORI =================
  Widget _buildCategoryPage() {
    return Column(
      children: [
        _buildSearchBar(),
        Expanded(child: _buildCategoryGrid()),
      ],
    );
  }

  // ================= SEARCH BAR =================
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari kategori',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ================= GRID KATEGORI =================
  Widget _buildCategoryGrid() {
    if (filteredCategories.isEmpty) {
      return const Center(
        child: Text(
          'Kategori tidak ditemukan',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 3 / 2.3,
      ),
      itemBuilder: (context, index) {
        final category = filteredCategories[index];
        return _categoryCard(
          name: category['name'],
          icon: category['icon'],
        );
      },
    );
  }

  // ================= CARD KATEGORI =================
  Widget _categoryCard({
    required String name,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryPage(selectedCategory: name),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: Icon(icon, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PRODUK PER KATEGORI =================
  Widget _buildProductByCategory(String category) {
    final List<Product> products =
        productList.where((p) => p.category == category).toList();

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