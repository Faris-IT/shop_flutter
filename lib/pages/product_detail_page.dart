import 'package:flutter/material.dart';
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
        actions: [
          IconButton(
            icon: Icon(
              isWishlist ? Icons.bookmark : Icons.bookmark_border,
              color: Colors.blue,
            ),
            onPressed: () async {
              await LocalStorageService.toggleWishlist(widget.product);
              isWishlist = !isWishlist;
              setState(() {});
            },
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
                color: Colors.blue),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange),
              const SizedBox(width: 4),
              Text(averageRating.toStringAsFixed(1)),
              const SizedBox(width: 6),
              Text('(${reviews.length} ulasan)'),
            ],
          ),

          const SizedBox(height: 8),

          Text('Stok: ${widget.product.stock}',
              style: const TextStyle(color: Colors.green)),

          if (widget.product.stock <= 5)
            const Text('Stok hampir habis!',
                style: TextStyle(color: Colors.red)),

          const Divider(height: 32),

          const Text('Deskripsi Produk',
              style: TextStyle(fontWeight: FontWeight.bold)),

          const SizedBox(height: 8),

          Text(widget.product.description),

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
          const Text(
            'Beli produk ini dulu untuk memberi ulasan',
            style: TextStyle(color: Colors.grey),
          )
        else
          Column(
            children: [
              Row(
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
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      if (_reviewController.text.isEmpty) return;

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
                    },
                    child: Text(userReview != null ? 'Edit' : 'Kirim'),
                  ),
                ],
              ),
            ],
          ),

        const SizedBox(height: 12),

        // ================= LIST REVIEW =================
        ...reviews.map(
          (r) => Card(
            child: ListTile(
              title: Row(
                children: [
                  Text(r.username),
                  // ✅ UPDATE: Cek berdasarkan userId bukan username
                  if (r.userId == userReview?.userId)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        '(Anda)',
                        style: TextStyle(color: Colors.blue, fontSize: 12),
                      ),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                        r.rating.toInt(),
                        (_) => const Icon(Icons.star,
                            size: 14, color: Colors.orange)),
                  ),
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
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Text('Jumlah'),
          const SizedBox(width: 16),
          IconButton(
            onPressed: quantity > 1
                ? () => setState(() => quantity--)
                : null,
            icon: const Icon(Icons.remove),
          ),
          Text(quantity.toString()),
          IconButton(
            onPressed: quantity < widget.product.stock
                ? () => setState(() => quantity++)
                : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  // ================= BUTTON =================
  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () async {
                final cart =
                    await LocalStorageService.getCart();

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

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Masuk keranjang')),
                );
              },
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
              child: const Text('Beli Sekarang'),
            ),
          ),
        ],
      ),
    );
  }
}