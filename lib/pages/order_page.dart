import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/local_storage_service.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<Order> orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  // --------------------- LOAD ORDERS ---------------------
  Future<void> _loadOrders() async {
    orders = await LocalStorageService.getOrders();
    setState(() {});
    _simulateStatuses();
  }

  // --------------------- HAPUS ORDER ---------------------
  Future<void> _removeOrder(int index) async {
    orders.removeAt(index);
    await LocalStorageService.saveOrders(orders);
    _loadOrders();
  }

  // --------------------- HAPUS SEMUA ---------------------
  Future<void> _clearAllOrders() async {
    await LocalStorageService.clearOrders();
    _loadOrders();
  }

  // --------------------- SIMULASI STATUS ---------------------
  void _simulateStatuses() {
    for (var order in orders) {
      if (order.status == 'Diproses') {
        _simulateOrderStatus(order);
      }
    }
  }

  void _simulateOrderStatus(Order order) {
    Future.delayed(const Duration(seconds: 10), () async {
      final idx = orders.indexWhere((o) => o.id == order.id);
      if (idx == -1) return;

      orders[idx] = orders[idx].copyWith(status: 'Dikirim');
      await LocalStorageService.saveOrders(orders);
      if (mounted) setState(() {});

      Future.delayed(const Duration(seconds: 10), () async {
        final idx2 = orders.indexWhere((o) => o.id == order.id);
        if (idx2 == -1) return;

        orders[idx2] = orders[idx2].copyWith(status: 'Selesai');
        await LocalStorageService.saveOrders(orders);
        if (mounted) setState(() {});
      });
    });
  }

  // --------------------- WARNA STATUS ---------------------
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'diproses':
        return Colors.orange;
      case 'dikirim':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // --------------------- FORMAT TANGGAL ---------------------
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: () async {
              if (orders.isEmpty) return;

              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Semua Riwayat'),
                  content: const Text(
                      'Apakah Anda yakin ingin menghapus semua riwayat pesanan?'),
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
                await _clearAllOrders();
              }
            },
          ),
        ],
      ),
      body: orders.isEmpty
          ? const Center(child: Text('Belum ada pesanan'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ExpansionTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Order #${order.id}'),
                        Text(
                          order.status,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _statusColor(order.status),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text('Tanggal: ${_formatDate(order.createdAt)}'),
                    children: [
                      Column(
                        children: [
                          // ================= ITEMS =================
                          ...order.items.map(
                            (item) => ListTile(
                              title: Text(item.product.name),
                              subtitle: Text(
                                  'Rp ${item.product.price.toStringAsFixed(0)} x ${item.quantity}'),
                              trailing: Text(
                                  'Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}'),
                            ),
                          ),

                          const Divider(),

                          // ================= DETAIL =================
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Alamat: ${order.address}'),
                                Text('Pengiriman: ${order.shippingMethod}'),
                                Text('Pembayaran: ${order.paymentMethod}'),

                                const SizedBox(height: 8),

                                // 🔥 Harga asli
                                if (order.discount > 0)
                                  Text(
                                    'Rp ${order.totalPrice.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.grey,
                                    ),
                                  ),

                                // 🔥 Diskon
                                if (order.discount > 0)
                                  Text(
                                    '- Rp ${order.discount.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold),
                                  ),

                                // 🔥 Voucher
                                if (order.voucherTitle != null)
                                  Text(
                                    'Voucher: ${order.voucherTitle} (${order.voucherDiscount?.toStringAsFixed(0)}%)',
                                    style: const TextStyle(color: Colors.orange),
                                  ),

                                const SizedBox(height: 6),

                                // 🔥 Total bayar
                                Text(
                                  'Total Bayar: Rp ${order.total.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _removeOrder(index),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}