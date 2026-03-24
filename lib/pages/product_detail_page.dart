import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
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

  @override
  void initState() {
    super.initState();
    _loadWishlistStatus();
  }

  Future<void> _loadWishlistStatus() async {
    isWishlist =
        await LocalStorageService.isInWishlist(widget.product.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          // ================= WISHLIST =================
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

  // ================= IMAGE SLIDER =================
  Widget _buildImageSlider() {
    return SizedBox(
      height: 260,
      child: PageView.builder(
        itemCount: widget.product.images.length,
        itemBuilder: (context, index) {
          return Image.asset(
            widget.product.images[index],
            fit: BoxFit.cover,
            width: double.infinity,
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
          Text(
            widget.product.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Rp ${widget.product.price.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange, size: 20),
              const SizedBox(width: 4),
              Text(widget.product.rating.toString()),
              const SizedBox(width: 8),
              const Text('(120 ulasan)'),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Stok: ${widget.product.stock}',
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),

          // 🔥 BONUS: stok hampir habis
          if (widget.product.stock <= 5)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Stok hampir habis!',
                style: TextStyle(color: Colors.red),
              ),
            ),

          const Divider(height: 32),

          const Text(
            'Deskripsi Produk',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 8),

          Text(
            widget.product.description,
            style: const TextStyle(height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  // ================= QUANTITY =================
  Widget _buildQuantitySelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text(
            'Jumlah',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 16),

          IconButton(
            onPressed: quantity > 1
                ? () => setState(() => quantity--)
                : null,
            icon: const Icon(Icons.remove),
          ),

          Text(
            quantity.toString(),
            style: const TextStyle(fontSize: 16),
          ),

          IconButton(
            onPressed: quantity < widget.product.stock
                ? () => setState(() => quantity++)
                : null,
            icon: const Icon(Icons.add),
          ),

          const SizedBox(width: 8),

          Text(
            'Stok: ${widget.product.stock}',
            style: const TextStyle(color: Colors.grey),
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
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ================= ADD TO CART =================
          Expanded(
            child: OutlinedButton(
              onPressed: widget.product.stock == 0
                  ? null
                  : () async {
                      final cart =
                          await LocalStorageService.getCart();

                      final index = cart.indexWhere(
                        (item) =>
                            item.product.id == widget.product.id,
                      );

                      if (index != -1) {
                        final newQty =
                            cart[index].quantity + quantity;
                        cart[index].quantity =
                            newQty <= widget.product.stock
                                ? newQty
                                : widget.product.stock;
                      } else {
                        cart.add(
                          CartItem(
                            product: widget.product,
                            quantity: quantity,
                          ),
                        );
                      }

                      await LocalStorageService.saveCart(cart);

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Produk berhasil ditambahkan ke keranjang'),
                        ),
                      );
                    },
              child: const Text('Tambah ke Keranjang'),
            ),
          ),

          const SizedBox(width: 12),

          // ================= BUY NOW =================
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
              onPressed: widget.product.stock == 0
                  ? null
                  : () async {
                      if (quantity > widget.product.stock) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Stok tidak mencukupi',)),
                        );
                        return;
                      }

                      final buyNowItem = CartItem(
                        product: widget.product,
                        quantity: quantity,
                      );

                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckoutPage(
                            selectedItems: [buyNowItem],
                          ),
                        ),
                      );

                      if (result == true && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Pembelian berhasil')),
                        );
                      }
                    },
              child: const Text('Beli Sekarang', style: TextStyle(color: Colors.white),),
            ),
          ),
        ],
      ),
    );
  }
}