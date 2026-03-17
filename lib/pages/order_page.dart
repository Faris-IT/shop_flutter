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
    _simulateStatuses(); // jalankan simulasi status otomatis
  }

  // --------------------- HAPUS ORDER ---------------------
  Future<void> _removeOrder(int index) async {
    orders.removeAt(index);
    await LocalStorageService.saveOrders(orders);
    _loadOrders();
  }

  // --------------------- HAPUS SEMUA ORDER ---------------------
  Future<void> _clearAllOrders() async {
    await LocalStorageService.clearOrders();
    _loadOrders();
  }

  // --------------------- SIMULASI STATUS OTOMATIS ---------------------
  void _simulateStatuses() {
    for (var order in orders) {
      if (order.status == 'Diproses') {
        _simulateOrderStatus(order);
      }
    }
  }

  void _simulateOrderStatus(Order order) {
    // Setelah 10 detik, ubah ke Dikirim
    Future.delayed(const Duration(seconds: 10), () async {
      final idx = orders.indexWhere((o) => o.id == order.id);
      if (idx == -1) return;

      orders[idx] = orders[idx].copyWith(status: 'Dikirim');
      await LocalStorageService.saveOrders(orders);
      if (mounted) setState(() {});

      // Setelah 10 detik lagi, ubah ke Selesai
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
                    subtitle: Text(
                        'Tanggal: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
                    children: [
                      Column(
                        children: [
                          ...order.items.map(
                            (item) => ListTile(
                              title: Text(item.product.name),
                              subtitle: Text(
                                  'Rp ${item.product.price.toStringAsFixed(0)} x ${item.quantity}'),
                              trailing: Text(
                                  'Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Alamat: ${order.address}'),
                                Text('Metode Kirim: ${order.shippingMethod}'),
                                Text('Metode Bayar: ${order.paymentMethod}'),
                                Text(
                                    'Total: Rp ${order.total.toStringAsFixed(0)}'),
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