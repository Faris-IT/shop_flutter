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

  void _loadOrders() async {
    orders = await LocalStorageService.getOrders();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: orders.isEmpty
          ? const Center(child: Text('Belum ada pesanan'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                        'Order #${order.id} - ${order.status}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tanggal: ${order.createdAt.toLocal()}'),
                        Text('Total: Rp ${order.total.toStringAsFixed(0)}'),
                        Text('Metode: ${order.paymentMethod}'),
                        Text('Alamat: ${order.address}'),
                        Text('Produk: ${order.items.length} item'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
