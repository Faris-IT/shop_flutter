import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/voucher_model.dart';
import '../services/local_storage_service.dart';
import '../data/voucher_data.dart';
import 'map_picker_page.dart'; // ✅ Import map picker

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
  String selectedAddress = ""; // ✅ State untuk alamat

  List<Voucher> displayedVouchers = [];
  Voucher? selectedVoucher;

  Timer? _timer;
  int remainingSeconds = 30;

  final Random _random = Random();

  bool isLoading = true;

  Map<String, bool> voucherStatus = {};

  bool payWithPoints = false;

  int userPoints = 0;

  @override
  void initState() {
    super.initState();
    items = widget.selectedItems;

    _initCheckout();
    _startTimer();
  }

  Future<void> _initCheckout() async {
    voucherStatus = await LocalStorageService.getVoucherStatus();
    _refreshVoucher();

    userPoints = await LocalStorageService.getPoints();

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _refreshVoucher() {
    final available = voucherList.map((v) {
      return v.copyWith(
        available: voucherStatus[v.id] ?? true,
      );
    }).where((v) => v.available).toList();

    available.shuffle(_random);

    setState(() {
      displayedVouchers = available.take(3).toList();
      remainingSeconds = 30;
      selectedVoucher = null;
    });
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

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  bool _isVoucherValid(Voucher v) {
    return totalPrice >= v.minPurchase && v.available;
  }

  double get totalDiscount {
    if (selectedVoucher == null) return 0;
    if (!_isVoucherValid(selectedVoucher!)) return 0;

    return totalPrice * (selectedVoucher!.discount / 100);
  }

  double get finalPrice {
    double price = totalPrice - totalDiscount;
    if (payWithPoints) {
      price -= userPoints.toDouble();
      if (price < 0) price = 0;
    }
    return price;
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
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
                      _addressSection(), // ✅ Menggunakan widget alamat baru

                      _sectionTitle('Metode Pengiriman'),
                      _shippingMethod(),

                      _sectionTitle('Metode Pembayaran'),
                      _paymentMethod(),

                      _sectionTitle('Ringkasan Pesanan'),
                      _orderSummary(),

                      _sectionTitle('Voucher'),
                      _voucherHeader(),
                      _voucherSection(),

                      _sectionTitle('Bayar dengan Faris Poin'),
                      _pointSection(),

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

  // ✅ Widget alamat baru dengan Map Picker
  Widget _addressSection() {
    return Card(
      child: ListTile(
        title: Text(
          selectedAddress.isEmpty
              ? 'Pilih Alamat'
              : selectedAddress,
        ),
        trailing: const Icon(Icons.location_on),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MapPickerPage(),
            ),
          );

          if (result != null) {
            setState(() {
              selectedAddress = result;
            });
          }
        },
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
          subtitle:
              Text('${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}'),
          trailing:
              Text('Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}'),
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
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Min belanja Rp ${v.minPurchase.toStringAsFixed(0)}'),
                      if (!isValid)
                        const Text(
                          'Tidak memenuhi syarat',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
                if (isSelected) const Icon(Icons.check_circle, color: Colors.orange)
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _pointSection() {
    return CheckboxListTile(
      value: payWithPoints,
      onChanged: (value) {
        setState(() {
          payWithPoints = value!;
        });
      },
      title: Text('Gunakan Faris Poin (Saldo: $userPoints)'),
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
    // ✅ Validasi alamat baru
    if (selectedAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih alamat dulu')),
      );
      return;
    }

    if (selectedVoucher != null) {
      await LocalStorageService.useVoucher(selectedVoucher!.id);
    }

    if (payWithPoints) {
      await LocalStorageService.subtractPoints(userPoints);
    }

    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch,
      items: items,
      totalPrice: totalPrice,
      discount: totalDiscount,
      total: finalPrice,
      address: selectedAddress, // ✅ Menggunakan selectedAddress
      shippingMethod: selectedShipping,
      paymentMethod: selectedPayment,
      status: 'Diproses',
      voucherTitle: selectedVoucher?.title,
      voucherDiscount: selectedVoucher?.discount,
      usedPoints: payWithPoints ? userPoints : 0,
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