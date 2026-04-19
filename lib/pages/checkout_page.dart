import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/voucher_model.dart';
import '../services/local_storage_service.dart';
import '../data/voucher_data.dart';
import 'map_picker_page.dart';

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
  
  // ✅ Alamat dengan tipe Map untuk menyimpan lengkap data
  Map<String, dynamic> selectedAddress = {
    "address": "",
    "lat": 0.0,
    "lng": 0.0,
  };
  
  bool useMainAddress = false;

  List<Voucher> displayedVouchers = [];
  Voucher? selectedVoucher;

  Timer? _timer;
  int remainingSeconds = 30;

  final Random _random = Random();

  bool isLoading = true;

  Map<String, bool> voucherStatus = {};

  bool payWithPoints = false;

  int userPoints = 0;
  
  Map<String, dynamic> mainAddress = {
    "address": "Belum diatur",
    "lat": 0.0,
    "lng": 0.0,
  };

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
    
    mainAddress = await LocalStorageService.getMainAddress();
    
    if (mainAddress['address'] != "Belum diatur" && mainAddress['address'].toString().isNotEmpty) {
      useMainAddress = true;
      selectedAddress = Map<String, dynamic>.from(mainAddress);
    }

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
  
  String get displayAddress {
    if (useMainAddress && mainAddress['address'] != "Belum diatur") {
      return mainAddress['address'];
    } else if (!useMainAddress && selectedAddress['address'].toString().isNotEmpty) {
      return selectedAddress['address'];
    } else {
      return "Pilih Alamat";
    }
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

  Widget _addressSection() {
    return Column(
      children: [
        if (mainAddress['address'] != "Belum diatur" && mainAddress['address'].toString().isNotEmpty)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: RadioListTile<bool>(
              value: true,
              groupValue: useMainAddress,
              onChanged: (value) {
                setState(() {
                  useMainAddress = true;
                  selectedAddress = Map<String, dynamic>.from(mainAddress);
                });
              },
              title: const Text(
                'Alamat Utama',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(mainAddress['address'].toString()),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
        
        Card(
          child: RadioListTile<bool>(
            value: false,
            groupValue: useMainAddress,
            onChanged: (value) {
              setState(() {
                useMainAddress = false;
              });
            },
            title: const Text(
              'Alamat Lain',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: useMainAddress 
                ? null 
                : Text(selectedAddress['address'].toString().isEmpty ? 'Belum dipilih' : selectedAddress['address'].toString()),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ),
        
        if (!useMainAddress)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: _pickAddress,
              icon: const Icon(Icons.map),
              label: const Text('Pilih Lokasi di Peta'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MapPickerPage(),
      ),
    );

    // ✅ Handle result sebagai Map
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        selectedAddress = Map<String, dynamic>.from(result);
      });
    }
  }

  Widget _shippingMethod() {
    return Column(
      children: [
        RadioListTile<String>(
          value: 'Reguler',
          groupValue: selectedShipping,
          onChanged: (value) => setState(() => selectedShipping = value!),
          title: const Text('Reguler (3–5 hari)'),
          subtitle: const Text('Rp 10.000'),
        ),
        RadioListTile<String>(
          value: 'Express',
          groupValue: selectedShipping,
          onChanged: (value) => setState(() => selectedShipping = value!),
          title: const Text('Express (1–2 hari)'),
          subtitle: const Text('Rp 20.000'),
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
      children: [
        ...items.map((item) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Image.asset(
              item.product.images.first,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
            title: Text(item.product.name),
            subtitle: Text('${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}'),
            trailing: Text('Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}'),
          );
        }).toList(),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal'),
              Text('Rp ${totalPrice.toStringAsFixed(0)}'),
            ],
          ),
        ),
        if (totalDiscount > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Diskon (${selectedVoucher?.discount.toStringAsFixed(0)}%)'),
                Text('- Rp ${totalDiscount.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.green)),
              ],
            ),
          ),
        if (payWithPoints && userPoints > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Poin digunakan'),
                Text('- Rp ${userPoints.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.green)),
              ],
            ),
          ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                'Rp ${finalPrice.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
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
      subtitle: const Text('1 Poin = Rp 1'),
    );
  }

  Widget _payButton() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  'Rp ${finalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _payNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: const Text('Bayar Sekarang'),
          ),
        ],
      ),
    );
  }

  // ================= ACTION =================

  void _payNow() async {
    String finalAddress = "";
    
    if (useMainAddress) {
      if (mainAddress['address'] == "Belum diatur" || mainAddress['address'].toString().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan atur alamat utama terlebih dahulu di halaman Akun')),
        );
        return;
      }
      finalAddress = mainAddress['address'].toString();
    } else {
      if (selectedAddress['address'].toString().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan pilih alamat pengiriman')),
        );
        return;
      }
      finalAddress = selectedAddress['address'].toString();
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
      address: finalAddress,
      shippingMethod: selectedShipping,
      paymentMethod: selectedPayment,
      status: 'Diproses',
      voucherTitle: selectedVoucher?.title,
      voucherDiscount: selectedVoucher?.discount,
      usedPoints: payWithPoints ? userPoints : 0,
      createdAt: DateTime.now(),
    );

    await LocalStorageService.addOrder(order);
    await LocalStorageService.clearCart();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembayaran berhasil! Pesanan Anda sedang diproses.')),
    );

    Navigator.pop(context, true);
  }
}