import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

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

  // ================= SHIPPING =================
  String selectedShipping = 'Reguler';
  final Map<String, int> shippingCosts = {
    'Reguler': 10000,
    'Express': 25000,
    'Same Day': 50000,
  };

  // ================= PAYMENT =================
  String selectedPayment = 'Transfer Bank';
  String? selectedBank;
  String? selectedEWallet;

  // Daftar Bank Indonesia
  final List<Map<String, String>> banks = [
    {'name': 'BCA', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7b/Bank_Central_Asia_logo.svg/200px-Bank_Central_Asia_logo.svg.png'},
    {'name': 'Mandiri', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8c/Bank_Mandiri_logo_2016.svg/200px-Bank_Mandiri_logo_2016.svg.png'},
    {'name': 'BNI', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/55/BNI_logo.svg/200px-BNI_logo.svg.png'},
    {'name': 'BRI', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/BRI_2020_logo.svg/200px-BRI_2020_logo.svg.png'},
    {'name': 'CIMB Niaga', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e9/CIMB_Niaga_logo.svg/200px-CIMB_Niaga_logo.svg.png'},
    {'name': 'Danamon', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/66/Bank_Danamon_logo.png/200px-Bank_Danamon_logo.png'},
    {'name': 'Permata', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/54/Bank_Permata_logo.png/200px-Bank_Permata_logo.png'},
    {'name': 'Maybank', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/35/Maybank_logo.svg/200px-Maybank_logo.svg.png'},
    {'name': 'OCBC NISP', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/OCBC_NISP_logo.png/200px-OCBC_NISP_logo.png'},
    {'name': 'BTN', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f5/BTN_logo.png/200px-BTN_logo.png'},
  ];

  // Daftar E-Wallet Indonesia
  final List<Map<String, String>> eWallets = [
    {'name': 'GoPay', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/59/Gopay_logo.svg/200px-Gopay_logo.svg.png'},
    {'name': 'OVO', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/03/OVO_logo_2023.png/200px-OVO_logo_2023.png'},
    {'name': 'Dana', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7f/Dana_logo.svg/200px-Dana_logo.svg.png'},
    {'name': 'LinkAja', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/ec/LinkAja_logo.svg/200px-LinkAja_logo.svg.png'},
    {'name': 'ShopeePay', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f3/Shopee_logo.svg/200px-Shopee_logo.svg.png'},
    {'name': 'ISaku', 'logo': 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/ISaku_logo.png/200px-ISaku_logo.png'},
  ];

  // ================= VOUCHER =================
  List<Voucher> displayedVouchers = [];
  Voucher? selectedVoucher;
  Timer? _timer;
  int remainingSeconds = 30;
  final Random _random = Random();
  Map<String, bool> voucherStatus = {};

  // ================= ADDRESS =================
  Map<String, dynamic> mainAddress = {
    "address": "Belum diatur",
    "lat": 0.0,
    "lng": 0.0,
  };
  
  String? selectedAddress;
  String? otherAddress;
  bool useMainAddress = true;

  // ================= OTHER =================
  bool isLoading = true;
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
    
    // Load main address
    mainAddress = await LocalStorageService.getMainAddress();

    if (mounted) {
      setState(() {
        isLoading = false;
        if (mainAddress['address'] != 'Belum diatur') {
          useMainAddress = true;
          selectedAddress = mainAddress['address'];
        }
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

  double get subtotal =>
      items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  double get shippingCost => (shippingCosts[selectedShipping] ?? 10000).toDouble();

  bool _isVoucherValid(Voucher v) {
    return subtotal >= v.minPurchase && v.available;
  }

  double get totalDiscount {
    if (selectedVoucher == null) return 0;
    if (!_isVoucherValid(selectedVoucher!)) return 0;

    return subtotal * (selectedVoucher!.discount / 100);
  }

  double get totalPrice {
    double price = subtotal + shippingCost - totalDiscount;
    if (payWithPoints) {
      price -= userPoints.toDouble();
      if (price < 0) price = 0;
    }
    return price;
  }

  String get finalAddress {
    if (useMainAddress) {
      return mainAddress['address'] ?? 'Belum diatur';
    } else {
      return otherAddress ?? '';
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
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
                      const SizedBox(height: 16),

                      _sectionTitle('Metode Pengiriman'),
                      _shippingMethod(),
                      const SizedBox(height: 16),

                      _sectionTitle('Metode Pembayaran'),
                      _paymentMethod(),
                      const SizedBox(height: 16),

                      _sectionTitle('Ringkasan Pesanan'),
                      _orderSummary(),
                      _priceDetail(),
                      const SizedBox(height: 16),

                      _sectionTitle('Voucher'),
                      _voucherHeader(),
                      _voucherSection(),
                      const SizedBox(height: 16),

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
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _addressSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Radio button untuk memilih jenis alamat
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    value: true,
                    groupValue: useMainAddress,
                    onChanged: (value) {
                      setState(() {
                        useMainAddress = true;
                        selectedAddress = mainAddress['address'];
                      });
                    },
                    title: const Text('Alamat Utama'),
                    subtitle: Text(
                      mainAddress['address'] ?? 'Belum diatur',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    contentPadding: EdgeInsets.zero,
                    activeColor: Colors.orange,
                  ),
                ),
              ],
            ),
            
            // Radio button untuk alamat lain
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    value: false,
                    groupValue: useMainAddress,
                    onChanged: (value) {
                      setState(() {
                        useMainAddress = false;
                        selectedAddress = otherAddress;
                      });
                    },
                    title: const Text('Alamat Lain'),
                    contentPadding: EdgeInsets.zero,
                    activeColor: Colors.orange,
                  ),
                ),
              ],
            ),
            
            // Tampilkan tombol pilih alamat jika memilih alamat lain
            if (!useMainAddress)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 8),
                child: GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapPickerPage()),
                    );

                    if (result != null && result is Map<String, dynamic>) {
                      setState(() {
                        otherAddress = result['address'] ?? '';
                        selectedAddress = otherAddress;
                      });
                    } else if (result != null && result is String) {
                      setState(() {
                        otherAddress = result;
                        selectedAddress = otherAddress;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.add_location, color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            otherAddress?.isEmpty ?? true
                                ? 'Pilih Alamat Lain'
                                : otherAddress!,
                            style: TextStyle(
                              color: (otherAddress?.isEmpty ?? true)
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _shippingMethod() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: shippingCosts.keys.map((method) {
          return RadioListTile<String>(
            value: method,
            groupValue: selectedShipping,
            onChanged: (value) => setState(() => selectedShipping = value!),
            title: Text(method),
            subtitle: Text('Rp ${shippingCosts[method]!.toStringAsFixed(0)}'),
            secondary: Icon(
              method == 'Reguler'
                  ? Icons.local_shipping
                  : method == 'Express'
                      ? Icons.flash_on
                      : Icons.access_time,
              color: Colors.orange,
            ),
            activeColor: Colors.orange,
          );
        }).toList(),
      ),
    );
  }

  Widget _paymentMethod() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // Transfer Bank
          RadioListTile<String>(
            value: 'Transfer Bank',
            groupValue: selectedPayment,
            onChanged: (value) {
              setState(() {
                selectedPayment = value!;
                selectedBank = null;
                selectedEWallet = null;
              });
            },
            title: const Text('Transfer Bank'),
            secondary: const Icon(Icons.account_balance, color: Colors.orange),
            activeColor: Colors.orange,
          ),
          if (selectedPayment == 'Transfer Bank') _bankDropdown(),
          
          const Divider(height: 1),
          
          // COD
          RadioListTile<String>(
            value: 'COD',
            groupValue: selectedPayment,
            onChanged: (value) {
              setState(() {
                selectedPayment = value!;
                selectedBank = null;
                selectedEWallet = null;
              });
            },
            title: const Text('COD (Bayar di Tempat)'),
            secondary: const Icon(Icons.money, color: Colors.orange),
            activeColor: Colors.orange,
          ),
          
          const Divider(height: 1),
          
          // E-Wallet
          RadioListTile<String>(
            value: 'E-Wallet',
            groupValue: selectedPayment,
            onChanged: (value) {
              setState(() {
                selectedPayment = value!;
                selectedBank = null;
                selectedEWallet = null;
              });
            },
            title: const Text('E-Wallet'),
            secondary: const Icon(Icons.phone_android, color: Colors.orange),
            activeColor: Colors.orange,
          ),
          if (selectedPayment == 'E-Wallet') _eWalletDropdown(),
        ],
      ),
    );
  }

  Widget _bankDropdown() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Text(
            'Pilih Bank',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedBank,
                hint: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Pilih Bank'),
                ),
                isExpanded: true,
                icon: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.arrow_drop_down),
                ),
                items: banks.map((bank) {
                  return DropdownMenuItem<String>(
                    value: bank['name'],
                    child: Row(
                      children: [
                        CachedNetworkImage(
                          imageUrl: bank['logo']!,
                          width: 30,
                          height: 30,
                          placeholder: (context, url) => 
                              const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 2)),
                          errorWidget: (context, url, error) => 
                              const Icon(Icons.account_balance, size: 30),
                        ),
                        const SizedBox(width: 12),
                        Text(bank['name']!),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBank = value;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eWalletDropdown() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Text(
            'Pilih E-Wallet',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedEWallet,
                hint: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Pilih E-Wallet'),
                ),
                isExpanded: true,
                icon: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.arrow_drop_down),
                ),
                items: eWallets.map((wallet) {
                  return DropdownMenuItem<String>(
                    value: wallet['name'],
                    child: Row(
                      children: [
                        CachedNetworkImage(
                          imageUrl: wallet['logo']!,
                          width: 30,
                          height: 30,
                          placeholder: (context, url) => 
                              const SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 2)),
                          errorWidget: (context, url, error) => 
                              const Icon(Icons.wallet, size: 30),
                        ),
                        const SizedBox(width: 12),
                        Text(wallet['name']!),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedEWallet = value;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderSummary() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: items.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      item.product.images.first,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                          Container(width: 50, height: 50, color: Colors.grey.shade200),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _priceDetail() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _priceRow('Subtotal', subtotal),
            _priceRow('Ongkos Kirim', shippingCost),
            if (totalDiscount > 0)
              _priceRow('Diskon Voucher', -totalDiscount, isDiscount: true),
            if (payWithPoints && userPoints > 0)
              _priceRow('Poin Digunakan', -userPoints.toDouble(), isDiscount: true),
            const Divider(),
            _priceRow('Total', totalPrice, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String title, double amount, {bool isDiscount = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            '${amount < 0 ? "- " : ""}Rp ${amount.abs().toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isDiscount ? Colors.green : (isTotal ? Colors.orange : Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _voucherHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Refresh dalam $remainingSeconds detik',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        TextButton(
          onPressed: _refreshVoucher,
          style: TextButton.styleFrom(foregroundColor: Colors.orange),
          child: const Text('Refresh'),
        ),
      ],
    );
  }

  Widget _voucherSection() {
    if (displayedVouchers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Tidak ada voucher tersedia',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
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
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isValid ? Colors.orange.shade50 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.orange : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${v.discount.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Min belanja Rp ${v.minPurchase.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      if (!isValid)
                        const Text(
                          'Tidak memenuhi syarat',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: Colors.orange),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _pointSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: CheckboxListTile(
        value: payWithPoints,
        onChanged: (value) {
          setState(() {
            payWithPoints = value!;
          });
        },
        title: Text('Gunakan Faris Poin (Saldo: $userPoints Poin)'),
        subtitle: Text(
          'Setara dengan Rp ${userPoints.toStringAsFixed(0)}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        secondary: const Icon(Icons.star, color: Colors.orange),
        activeColor: Colors.orange,
      ),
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
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  'Rp ${totalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              'Bayar',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // ================= ACTION =================

  void _payNow() async {
    // Validasi alamat
    if (finalAddress.isEmpty || finalAddress == 'Belum diatur') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih alamat terlebih dahulu')),
      );
      return;
    }

    // Validasi metode pembayaran
    if (selectedPayment == 'Transfer Bank' && selectedBank == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih bank terlebih dahulu')),
      );
      return;
    }

    if (selectedPayment == 'E-Wallet' && selectedEWallet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih e-wallet terlebih dahulu')),
      );
      return;
    }

    // Gunakan voucher jika ada
    if (selectedVoucher != null) {
      await LocalStorageService.useVoucher(selectedVoucher!.id);
    }

    // Kurangi poin jika bayar dengan poin
    if (payWithPoints) {
      await LocalStorageService.subtractPoints(userPoints);
    }

    // Buat payment detail
    String paymentDetail = selectedPayment;
    if (selectedPayment == 'Transfer Bank' && selectedBank != null) {
      paymentDetail = 'Transfer Bank - $selectedBank';
    } else if (selectedPayment == 'E-Wallet' && selectedEWallet != null) {
      paymentDetail = 'E-Wallet - $selectedEWallet';
    }

    // ✅ Ambil userId dari user yang sedang login
    final userId = await LocalStorageService.getCurrentUserId();

    // ✅ Buat order dengan userId
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: userId, // ✅ WAJIB: ID user yang melakukan order
      items: items,
      totalPrice: subtotal + shippingCost,
      discount: totalDiscount,
      total: totalPrice,
      address: finalAddress,
      shippingMethod: selectedShipping,
      paymentMethod: paymentDetail,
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
      const SnackBar(content: Text('Pembayaran berhasil!')),
    );

    Navigator.pop(context, true);
  }
}