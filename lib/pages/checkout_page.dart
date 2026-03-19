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

  static List<Voucher> allVouchersGlobal = [];
  static List<Voucher> displayedVouchersGlobal = [];
  static DateTime? lastRefreshTime;

  List<Voucher> displayedVouchers = [];
  Voucher? selectedVoucher;

  Timer? _timer;
  int remainingSeconds = 30;

  final Random _random = Random();

  bool isLoading = true; // 🔥 FIX utama (biar tidak blank)

  @override
  void initState() {
    super.initState();
    items = widget.selectedItems;

    _initVoucher();
    _startTimer();
  }

  // ================= INIT =================
  Future<void> _initVoucher() async {
    try {
      allVouchersGlobal = await LocalStorageService.getVouchers();

      if (allVouchersGlobal.isEmpty) {
        allVouchersGlobal = List.generate(
          20,
          (index) => Voucher(
            id: 'v${index + 1}',
            title: 'Voucher ${index + 1}',
            discount: (5 + _random.nextInt(26)).toDouble(),
            minPurchase: 50000.0 + _random.nextInt(5) * 50000,
            available: true,
          ),
        );

        await LocalStorageService.saveVouchers(allVouchersGlobal);
      }

      if (lastRefreshTime == null ||
          DateTime.now().difference(lastRefreshTime!).inSeconds >= 30) {
        _refreshVoucher();
      } else {
        displayedVouchers = displayedVouchersGlobal;
        remainingSeconds =
            30 - DateTime.now().difference(lastRefreshTime!).inSeconds;
      }
    } catch (e) {
      print('Error init voucher: $e');
    }

    // 🔥 penting supaya UI muncul
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _refreshVoucher() {
    final available =
        allVouchersGlobal.where((v) => v.available).toList();

    if (available.isEmpty) {
      displayedVouchers = [];
    } else {
      available.shuffle();
      displayedVouchersGlobal = available.take(3).toList();
      displayedVouchers = displayedVouchersGlobal;
    }

    lastRefreshTime = DateTime.now();
    remainingSeconds = 30;

    if (mounted) setState(() {});
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      if (remainingSeconds <= 0) {
        _refreshVoucher();
      } else {
        setState(() {
          remainingSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ================= LOGIC =================

  double get totalPrice => items.fold(
        0,
        (sum, item) => sum + (item.product.price * item.quantity),
      );

  bool _isVoucherValid(Voucher v) {
    return totalPrice >= v.minPurchase && v.available;
  }

  double get totalDiscount {
    if (selectedVoucher == null) return 0;
    if (!_isVoucherValid(selectedVoucher!)) return 0;

    return totalPrice * (selectedVoucher!.discount / 100);
  }

  double get finalPrice => totalPrice - totalDiscount;

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),

      // 🔥 FIX: loading dulu
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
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

                      _sectionTitle('Voucher'),
                      _voucherHeader(),
                      _voucherSection(),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),

      bottomSheet: isLoading ? null : _payButton(),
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
          onChanged: (value) => setState(() => selectedShipping = value!),
          title: const Text('Reguler (3–5 hari)'),
        ),
        RadioListTile<String>(
          value: 'Express',
          groupValue: selectedShipping,
          onChanged: (value) => setState(() => selectedShipping = value!),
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
          onChanged: (value) => setState(() => selectedPayment = value!),
          title: const Text('Transfer Bank'),
        ),
        RadioListTile<String>(
          value: 'COD',
          groupValue: selectedPayment,
          onChanged: (value) => setState(() => selectedPayment = value!),
          title: const Text('COD'),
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
              '${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}'),
          trailing: Text(
              'Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}'),
        );
      }).toList(),
    );
  }

  Widget _voucherHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Refresh dalam $remainingSeconds detik'),
        TextButton(
          onPressed: _refreshVoucher,
          child: const Text('Refresh'),
        ),
      ],
    );
  }

  Widget _voucherSection() {
    if (displayedVouchers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Tidak ada voucher tersedia'),
      );
    }

    return Column(
      children: displayedVouchers.map((v) {
        final isValid = _isVoucherValid(v);
        final isSelected = selectedVoucher?.id == v.id;

        return GestureDetector(
          onTap: isValid
              ? () {
                  setState(() {
                    selectedVoucher = isSelected ? null : v;
                  });
                }
              : null,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isValid ? Colors.orange.shade50 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.orange : Colors.grey,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${v.discount.toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      Text('Min belanja Rp ${v.minPurchase.toStringAsFixed(0)}'),
                      if (!isValid)
                        const Text(
                          'Tidak memenuhi syarat',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: Colors.orange)
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _payButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Rp ${finalPrice.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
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

  // ================= ACTION =================

  void _payNow() async {
    if (addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat harus diisi')),
      );
      return;
    }

    if (selectedVoucher != null) {
      selectedVoucher!.available = false;
      await LocalStorageService.updateVoucher(selectedVoucher!);
    }

    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch,
      items: items,
      totalPrice: totalPrice,
      discount: totalDiscount,
      total: finalPrice,
      address: addressController.text,
      shippingMethod: selectedShipping,
      paymentMethod: selectedPayment,
      status: 'Diproses',
      voucherTitle: selectedVoucher?.title,
      voucherDiscount: selectedVoucher?.discount,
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