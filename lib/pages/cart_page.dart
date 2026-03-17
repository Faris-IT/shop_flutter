import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../services/local_storage_service.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> cartItems = [];
  List<bool> selectedItems = [];
  bool selectAll = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  // ================= LOAD CART =================
  Future<void> _loadCart() async {
    cartItems = await LocalStorageService.getCart();
    selectedItems = List.generate(cartItems.length, (_) => false);
    selectAll = false;
    setState(() {});
  }

  // ================= SELECT ALL =================
  void _toggleSelectAll(bool? value) {
    selectAll = value ?? false;
    selectedItems = List.generate(cartItems.length, (_) => selectAll);
    setState(() {});
  }

  // ================= SELECT ITEM =================
  void _toggleItem(int index, bool? value) {
    selectedItems[index] = value ?? false;

    // cek apakah semua terpilih
    selectAll = selectedItems.every((e) => e);

    setState(() {});
  }

  // ================= HAPUS ITEM =================
  void _removeItem(int index) async {
    cartItems.removeAt(index);
    await LocalStorageService.saveCart(cartItems);
    await _loadCart();
  }

  // ================= CLEAR CART =================
  void _clearCart() async {
    if (cartItems.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Hapus semua barang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      cartItems.clear();
      await LocalStorageService.saveCart(cartItems);
      await _loadCart();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua barang dihapus')),
      );
    }
  }

  // ================= TOTAL =================
  double get totalPrice {
    double total = 0;
    for (int i = 0; i < cartItems.length; i++) {
      if (selectedItems[i]) {
        total += cartItems[i].product.price * cartItems[i].quantity;
      }
    }
    return total;
  }

  // ================= CHECKOUT =================
  Future<void> _checkout() async {
    final selected = <CartItem>[];

    for (int i = 0; i < cartItems.length; i++) {
      if (selectedItems[i]) {
        selected.add(cartItems[i]);
      }
    }

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih produk terlebih dahulu')),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(selectedItems: selected),
      ),
    );

    // jika bayar berhasil
    if (result == true) {
      for (int i = selectedItems.length - 1; i >= 0; i--) {
        if (selectedItems[i]) {
          cartItems.removeAt(i);
        }
      }

      await LocalStorageService.saveCart(cartItems);
      await _loadCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearCart,
          ),
        ],
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Keranjang kosong'))
          : Column(
              children: [
                // ================= PILIH SEMUA =================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Checkbox(
                        value: selectAll,
                        onChanged: _toggleSelectAll,
                      ),
                      const Text('Pilih Semua'),
                    ],
                  ),
                ),

                // ================= LIST =================
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              // CHECKBOX
                              Checkbox(
                                value: selectedItems[index],
                                onChanged: (value) =>
                                    _toggleItem(index, value),
                              ),

                              // IMAGE
                              Image.asset(
                                item.product.images.first,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),

                              const SizedBox(width: 12),

                              // INFO
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rp ${item.product.price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    // QUANTITY
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove),
                                          onPressed: item.quantity > 1
                                              ? () async {
                                                  setState(() {
                                                    item.quantity--;
                                                  });
                                                  await LocalStorageService
                                                      .saveCart(cartItems);
                                                }
                                              : null,
                                        ),
                                        Text(item.quantity.toString()),
                                        IconButton(
                                          icon: const Icon(Icons.add),
                                          onPressed: item.quantity <
                                                  item.product.stock
                                              ? () async {
                                                  setState(() {
                                                    item.quantity++;
                                                  });
                                                  await LocalStorageService
                                                      .saveCart(cartItems);
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // DELETE
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () => _removeItem(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ================= FOOTER =================
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 4,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total: Rp ${totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _checkout,
                        child: const Text('Checkout'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}