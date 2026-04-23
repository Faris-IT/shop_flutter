import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/review_model.dart';
import '../services/local_storage_service.dart';
import 'checkout_page.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;
  bool isWishlist = false;

  final TextEditingController _reviewController = TextEditingController();
  int userRating = 5;

  List<Review> reviews = [];

  bool hasPurchased = false;
  Review? userReview;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _loadWishlistStatus();
    await _loadReviews();
    await _checkPurchase();
    await _loadUserReview();
  }

  // ================= WISHLIST =================
  Future<void> _loadWishlistStatus() async {
    isWishlist =
        await LocalStorageService.isInWishlist(widget.product.id);
    setState(() {});
  }

  Future<void> _toggleWishlist() async {
    await LocalStorageService.toggleWishlist(widget.product);
    isWishlist = !isWishlist;
    setState(() {});
  }

  // ================= SHARE PRODUCT =================
  void _shareProduct() {
    final text = '''
🛍️ ${widget.product.name}

💰 Harga: Rp ${widget.product.price.toStringAsFixed(0)}

📦 Stok: ${widget.product.stock} unit

⭐ Rating: ${averageRating.toStringAsFixed(1)} (${reviews.length} ulasan)

🔥 Cek produk ini sekarang di aplikasi Faris Store!
''';

    Share.share(text);
  }

  // ================= PURCHASE CHECK =================
  Future<void> _checkPurchase() async {
    hasPurchased =
        await LocalStorageService.hasPurchased(widget.product.id);
    setState(() {});
  }

  // ================= USER REVIEW =================
  Future<void> _loadUserReview() async {
    userReview =
        await LocalStorageService.getUserReview(widget.product.id);

    if (userReview != null) {
      userRating = userReview!.rating.toInt();
      _reviewController.text = userReview!.comment;
    }

    setState(() {});
  }

  // ================= LOAD REVIEWS =================
  Future<void> _loadReviews() async {
    final storedReviews =
        await LocalStorageService.getReviews(widget.product.id);

    if (storedReviews.isEmpty) {
      reviews = List.from(widget.product.reviews);
      await LocalStorageService.saveReviews(
          widget.product.id, reviews);
    } else {
      reviews = storedReviews;
    }

    setState(() {});
  }

  // ================= RATING =================
  double get averageRating {
    if (reviews.isEmpty) return 0;
    return reviews
            .map((r) => r.rating)
            .reduce((a, b) => a + b) /
        reviews.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          // 🔗 SHARE BUTTON
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareProduct,
            tooltip: 'Bagikan produk',
          ),
          // ❤️ WISHLIST
          IconButton(
            icon: Icon(
              isWishlist ? Icons.favorite : Icons.favorite_border,
              color: isWishlist ? Colors.red : Colors.white,
            ),
            onPressed: _toggleWishlist,
            tooltip: isWishlist ? 'Hapus dari wishlist' : 'Tambah ke wishlist',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildImageSlider(),
          Expanded(child: _buildContent()),
          _buildQuantitySelector(),
          _buildBottomButton(context),
        ],
      ),
    );
  }

  // ================= IMAGE =================
  Widget _buildImageSlider() {
    return SizedBox(
      height: 260,
      child: PageView.builder(
        itemCount: widget.product.images.length,
        itemBuilder: (context, index) {
          return Image.asset(
            widget.product.images[index],
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey.shade200,
              child: const Icon(Icons.image, size: 50, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }

  // ================= CONTENT =================
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.product.name,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),

          const SizedBox(height: 8),

          Text(
            'Rp ${widget.product.price.toStringAsFixed(0)}',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange),
              const SizedBox(width: 4),
              Text(averageRating.toStringAsFixed(1)),
              const SizedBox(width: 6),
              Text('(${reviews.length} ulasan)'),
              const Spacer(),
              // Tombol share kecil di konten (opsional)
              IconButton(
                icon: const Icon(Icons.share, size: 20, color: Colors.grey),
                onPressed: _shareProduct,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                tooltip: 'Bagikan',
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.inventory, size: 16, color: Colors.green),
              const SizedBox(width: 4),
              Text('Stok: ${widget.product.stock}',
                  style: const TextStyle(color: Colors.green)),
            ],
          ),

          if (widget.product.stock <= 5)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('⚠️ Stok hampir habis!',
                  style: TextStyle(color: Colors.red, fontSize: 12)),
            ),

          const Divider(height: 32),

          const Text('Deskripsi Produk',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

          const SizedBox(height: 8),

          Text(
            widget.product.description,
            style: const TextStyle(height: 1.5),
          ),

          const Divider(height: 32),

          _buildReviewSection(),
        ],
      ),
    );
  }

  // ================= REVIEW =================
  Widget _buildReviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ulasan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

        const SizedBox(height: 8),

        // ================= VALIDASI =================
        if (!hasPurchased)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Beli produk ini dulu untuk memberi ulasan',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButton<int>(
                      value: userRating,
                      items: List.generate(
                        5,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Row(
                            children: List.generate(
                                i + 1,
                                (_) => const Icon(Icons.star,
                                    size: 14, color: Colors.orange)),
                          ),
                        ),
                      ),
                      onChanged: (val) {
                        if (val != null)
                          setState(() => userRating = val);
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _reviewController,
                        decoration: const InputDecoration(
                          hintText: 'Tulis ulasan...',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        maxLines: 2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (_reviewController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tulis ulasan terlebih dahulu')),
                          );
                          return;
                        }

                        // ✅ UPDATE: Ambil userId dan username dari user yang login
                        final userId = await LocalStorageService.getCurrentUserId();
                        final username = await LocalStorageService.getUsername();

                        final newReview = Review(
                          userId: userId,
                          username: username,
                          rating: userRating.toDouble(),
                          comment: _reviewController.text,
                          date: DateTime.now(),
                        );

                        await LocalStorageService.addOrUpdateReview(
                            widget.product.id, newReview);

                        await _loadReviews();
                        await _loadUserReview();

                        _reviewController.clear();
                        
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Ulasan berhasil dikirim')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(userReview != null ? 'Edit' : 'Kirim'),
                    ),
                  ],
                ),
              ),
            ],
          ),

        const SizedBox(height: 12),

        // ================= LIST REVIEW =================
        if (reviews.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.chat_bubble_outline, size: 50, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'Belum ada ulasan',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          )
        else
          ...reviews.map(
            (r) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                title: Row(
                  children: [
                    Text(
                      r.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (r.userId == userReview?.userId)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Anda',
                          style: TextStyle(color: Colors.orange, fontSize: 10),
                        ),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                          r.rating.toInt(),
                          (_) => const Icon(Icons.star,
                              size: 14, color: Colors.orange)),
                    ),
                    const SizedBox(height: 4),
                    Text(r.comment),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(r.date),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Helper untuk format tanggal
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  // ================= QUANTITY =================
  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () => setState(() => quantity--)
                      : null,
                  icon: const Icon(Icons.remove, size: 20),
                  constraints: const BoxConstraints(minWidth: 32),
                  padding: EdgeInsets.zero,
                ),
                SizedBox(
                  width: 40,
                  child: Center(
                    child: Text(
                      quantity.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: quantity < widget.product.stock
                      ? () => setState(() => quantity++)
                      : null,
                  icon: const Icon(Icons.add, size: 20),
                  constraints: const BoxConstraints(minWidth: 32),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= BUTTON =================
  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () async {
                final cart = await LocalStorageService.getCart();

                final index = cart.indexWhere(
                    (item) => item.product.id == widget.product.id);

                if (index != -1) {
                  cart[index].quantity += quantity;
                } else {
                  cart.add(CartItem(
                      product: widget.product,
                      quantity: quantity));
                }

                await LocalStorageService.saveCart(cart);

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Masuk keranjang')),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
              ),
              child: const Text('Keranjang'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final item = CartItem(
                  product: widget.product,
                  quantity: quantity,
                );

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CheckoutPage(selectedItems: [item]),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Beli Sekarang'),
            ),
          ),
        ],
      ),
    );
  }
}