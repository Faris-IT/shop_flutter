import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/voucher_model.dart';
import '../services/local_storage_service.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItem> selectedItems;

  const CheckoutPage({super.key, required this.selectedItems});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late List<CartItem> items;

  String selectedShipping = 'Reguler';
  String selectedPayment = 'Transfer Bank';
  final TextEditingController addressController = TextEditingController();

  List<Voucher> allVouchers = [];
  List<Voucher> displayedVouchers = [];
  Map<String, Voucher> selectedVouchers = {};

  Timer? _voucherTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    items = widget.selectedItems;

    // Contoh: buat 20 voucher
    allVouchers = List.generate(20, (index) => Voucher(
      id: 'v${index+1}',
      title: 'Voucher ${index+1}',
      discount: (5 + _random.nextInt(26)).toDouble(), // 5%–30%
      available: true,
    ));

    _refreshDisplayedVouchers();
    _voucherTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _refreshDisplayedVouchers();
    });
  }

  @override
  void dispose() {
    _voucherTimer?.cancel();
    super.dispose();
  }

  void _refreshDisplayedVouchers() {
    // pilih 3 voucher random yang tersedia
    final availableVouchers = allVouchers.where((v) => v.available).toList();
    availableVouchers.shuffle();
    setState(() {
      displayedVouchers = availableVouchers.take(3).toList();
    });
  }

  double get totalPrice => items.fold(
        0,
        (sum, item) => sum + (item.product.price * item.quantity),
      );

  double get totalDiscount {
    double discount = 0;
    for (var v in selectedVouchers.values) {
      if (v.available) {
        discount += totalPrice * (v.discount / 100);
      }
    }
    return discount > totalPrice ? totalPrice : discount;
  }

  double get finalPrice => totalPrice - totalDiscount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: items.isEmpty
          ? const Center(child: Text('Tidak ada produk dipilih'))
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

                  _sectionTitle('Voucher Tersedia'),
                  _voucherSection(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
      bottomSheet: _payButton(),
    );
  }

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
      children: items.map((item) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Image.asset(
            item.product.images.first,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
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

  Widget _voucherSection() {
    return Column(
      children: displayedVouchers.map((v) {
        return CheckboxListTile(
          title: Text('${v.title} - ${v.discount.toStringAsFixed(0)}%'),
          value: selectedVouchers.containsKey(v.id),
          onChanged: v.available ? (bool? value) {
            setState(() {
              if (value == true) {
                selectedVouchers[v.id] = v;
              } else {
                selectedVouchers.remove(v.id);
              }
            });
          } : null,
          subtitle: !v.available ? const Text('Sudah dipakai', style: TextStyle(color: Colors.red)) : null,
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
        children: [
          Expanded(
            child: Text(
              'Total: Rp ${finalPrice.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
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

  void _payNow() async {
    if (addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat harus diisi')),
      );
      return;
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada produk dipilih')),
      );
      return;
    }

    // Tandai voucher sudah dipakai
    for (var v in selectedVouchers.values) {
      v.available = false;
      await LocalStorageService.updateVoucher(v);
    }

    // Buat order
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch,
      items: items,
      total: finalPrice,
      address: addressController.text,
      shippingMethod: selectedShipping,
      paymentMethod: selectedPayment,
      status: 'Diproses',
      createdAt: DateTime.now(),
    );

    await LocalStorageService.addOrder(order);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembayaran berhasil')),
    );

    Navigator.pop(context, true);
  }
}