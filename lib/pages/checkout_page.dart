import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../services/local_storage_service.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  List<CartItem> cartItems = [];

  String selectedShipping = 'Reguler';
  String selectedPayment = 'Transfer Bank';

  final TextEditingController addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() async {
    cartItems = await LocalStorageService.getCart();
    if (!mounted) return;
    setState(() {});
  }

  double get totalPrice => cartItems.fold(
        0,
        (sum, item) => sum + (item.product.price * item.quantity),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: cartItems.isEmpty
          ? const Center(child: Text('Keranjang kosong'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Alamat Pengiriman'),
                  _addressSection(),

                  _sectionTitle('Metode Pengiriman'),
                  _shippingMethod(),

                  _sectionTitle('Metode Pembayaran'),
                  _paymentMethod(),

                  _sectionTitle('Ringkasan Pesanan'),
                  _orderSummary(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
      bottomSheet: _payButton(),
    );
  }

  // ================= WIDGET =================

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _addressSection() {
    return TextField(
      controller: addressController,
      maxLines: 3,
      decoration: const InputDecoration(
        hintText: 'Masukkan alamat lengkap',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _shippingMethod() {
    return Column(
      children: [
        RadioListTile<String>(
          value: 'Reguler',
          groupValue: selectedShipping,
          onChanged: (value) {
            setState(() => selectedShipping = value!);
          },
          title: const Text('Reguler (3–5 hari)'),
        ),
        RadioListTile<String>(
          value: 'Express',
          groupValue: selectedShipping,
          onChanged: (value) {
            setState(() => selectedShipping = value!);
          },
          title: const Text('Express (1–2 hari)'),
        ),
      ],
    );
  }

  Widget _paymentMethod() {
    return Column(
      children: [
        RadioListTile<String>(
          value: 'Transfer Bank',
          groupValue: selectedPayment,
          onChanged: (value) {
            setState(() => selectedPayment = value!);
          },
          title: const Text('Transfer Bank'),
        ),
        RadioListTile<String>(
          value: 'COD',
          groupValue: selectedPayment,
          onChanged: (value) {
            setState(() => selectedPayment = value!);
          },
          title: const Text('COD (Bayar di Tempat)'),
        ),
      ],
    );
  }

  Widget _orderSummary() {
    return Column(
      children: cartItems.map((item) {
        return ListTile(
          title: Text(item.product.name),
          subtitle: Text(
            '${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}',
          ),
          trailing: Text(
            'Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}',
          ),
        );
      }).toList(),
    );
  }

  Widget _payButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.grey.shade300, blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total: Rp ${totalPrice.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          ElevatedButton(
            onPressed: _payNow,
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  // ================= PAY =================

  void _payNow() async {
    if (addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat harus diisi')),
      );
      return;
    }

    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang kosong')),
      );
      return;
    }

    // 🔹 1️⃣ Buat Order baru
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch,
      items: cartItems,
      total: totalPrice,
      address: addressController.text,
      shippingMethod: selectedShipping,
      paymentMethod: selectedPayment,
      status: 'Diproses',
      createdAt: DateTime.now(),
    );

    // 🔹 2️⃣ Simpan order ke shared_preferences
    await LocalStorageService.addOrder(order);

    // 🔹 3️⃣ Kosongkan cart
    await LocalStorageService.saveCart([]);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembayaran berhasil, order tersimpan')),
    );

    // 🔹 4️⃣ Kembali ke Home / halaman awal
    Navigator.popUntil(context, (route) => route.isFirst);
  }
}

