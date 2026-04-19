import 'package:flutter/material.dart';
import '../data/product_data.dart';
import '../models/product_model.dart';
import '../services/local_storage_service.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';
import 'order_page.dart';
import 'category_page.dart';
import 'wishlist_page.dart';
import 'poin_page.dart';
import 'account_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  int userPoints = 0;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  bool get isSearching => _searchController.text.trim().isNotEmpty;

  String selectedFilter = 'default';

  final List<String> categories = [
    'Komponen Komputer',
    'Aksesoris Komputer',
    'Perangkat Output & Input',
    'Jaringan & Internet',
    'Penyimpanan & Media',
    'Perlengkapan & Sparepart',
    'Gaming & Streaming',
    'Software & Digital',
    'Tools & Perawatan',
  ];

  final List<Product> displayedProducts = [];
  List<Product> filteredProducts = [];
  int currentProductIndex = 0;

  List<Product> recommendedProducts = [];

  @override
  void initState() {
    super.initState();

    _loadMoreProducts();
    _loadRecommendations();
    _loadPoints();

    _searchController.addListener(() async {
      _filterProducts();
      await _loadRecommendations();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMoreProducts();
      }
    });
  }

  // ================= LOAD FARIS POIN =================
  Future<void> _loadPoints() async {
    final points = await LocalStorageService.getPoints();
    setState(() {
      userPoints = points;
    });
  }

  // ================= LOAD PRODUCT =================
  void _loadMoreProducts() {
    for (int i = 0; i < 4; i++) {
      displayedProducts.add(productList[currentProductIndex]);
      currentProductIndex =
          (currentProductIndex + 1) % productList.length;
    }
    _filterProducts();
  }

  // ================= SEARCH + FILTER =================
  void _filterProducts() {
    final query = _searchController.text.toLowerCase().trim();

    List<Product> results;

    // 🔥 FIX: search dari semua produk
    if (query.isEmpty) {
      results = List.from(displayedProducts);
      selectedFilter = 'default'; // reset filter otomatis
    } else {
      results = productList
          .where((p) => p.name.toLowerCase().contains(query))
          .toList();
    }

    // 🔥 FILTER
    if (selectedFilter == 'murah') {
      results.sort((a, b) => a.price.compareTo(b.price));
    } else if (selectedFilter == 'mahal') {
      results.sort((a, b) => b.price.compareTo(a.price));
    } else if (selectedFilter == 'rating') {
      results.sort((a, b) => b.rating.compareTo(a.rating));
    }

    filteredProducts = results;

    setState(() {});
  }

  // ================= SMART RECOMMENDATION =================
  Future<List<Product>> getSmartRecommendations() async {
    final cart = await LocalStorageService.getCart();
    final wishlist = await LocalStorageService.getWishlist();

    List<Product> result = [];

    if (cart.isNotEmpty) {
      final lastProduct = cart.last.product;

      result = productList
          .where((p) =>
              p.category == lastProduct.category &&
              p.id != lastProduct.id)
          .toList();
    } else if (wishlist.isNotEmpty) {
      final lastProduct = wishlist.last;

      result = productList
          .where((p) =>
              p.category == lastProduct.category &&
              p.id != lastProduct.id)
          .toList();
    } else {
      result = List<Product>.from(productList);
    }

    result.shuffle();
    return result.take(6).toList();
  }

  Future<void> _loadRecommendations() async {
    final data = await getSmartRecommendations();

    setState(() {
      recommendedProducts = data;
    });
  }

  // ================= HOME =================
  Widget _homeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            if (isSearching) _buildFilter(),

            if (isSearching)
              _buildAllProduct()
            else ...[
              _buildBanner(),
              _buildPointCard(),
              _buildCategory(),
              _buildRecommendation(),
              _buildAllProduct(),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      const CategoryPage(),
      const CartPage(),
      const OrderPage(),
      const AccountPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: pages[_currentIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: isSearching
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();

                          selectedFilter = 'default';
                          filteredProducts =
                              List.from(displayedProducts);

                          FocusScope.of(context).unfocus();

                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Wishlist
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistPage()),
              );
              await _loadRecommendations();
            },
          ),

          // Orders
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderPage()),
              );
              await _loadRecommendations();
            },
          ),

          // Cart
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
              await _loadRecommendations();
            },
          ),
        ],
      ),
    );
  }

  // ================= FILTER =================
  Widget _buildFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _filterChip('Default', 'default'),
          const SizedBox(width: 8),
          _filterChip('Murah', 'murah'),
          const SizedBox(width: 8),
          _filterChip('Mahal', 'mahal'),
          const SizedBox(width: 8),
          _filterChip('Rating', 'rating'),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = selectedFilter == value;

    return GestureDetector(
      onTap: () {
        selectedFilter = value;
        _filterProducts();
      },
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.blue,
          ),
        ),
      ),
    );
  }

  // ================= BANNER =================
  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: const DecorationImage(
            image: AssetImage('assets/images/banner_promo.jpg'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ================= CART FARIS POIN =================
  Widget _buildPointCard() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PoinPage()),
        );

        // reload poin setelah balik dari game
        _loadPoints();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrange],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.stars, color: Colors.white, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Faris Poin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$userPoints Poin',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // ================= CATEGORY =================
  Widget _buildCategory() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kategori',
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (_, index) {
                final category = categories[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CategoryPage(selectedCategory: category),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(child: Text(category)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= RECOMMENDATION =================
  Widget _buildRecommendation() {
    if (recommendedProducts.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rekomendasi Untuk Kamu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recommendedProducts.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (_, index) =>
                _productCard(recommendedProducts[index]),
          ),
        ],
      ),
    );
  }

  // ================= ALL PRODUCT =================
  Widget _buildAllProduct() {
    if (filteredProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('Produk tidak ditemukan')),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 JUDUL DIKEMBALIKAN
          Text(
            isSearching ? 'Hasil Pencarian' : 'All Product',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (_, index) =>
                _productCard(filteredProducts[index]),
          ),
        ],
      ),
    );
  }

  // ================= PRODUCT CARD =================
  Widget _productCard(Product product) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ProductDetailPage(product: product),
          ),
        );
        await _loadRecommendations();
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
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) =>
          setState(() => _currentIndex = index),
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.category), label: 'Kategori'),
        BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang'),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Pesanan'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person), label: 'Akun'),
      ],
    );
  }
}