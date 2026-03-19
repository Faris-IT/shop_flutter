import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'services/local_storage_service.dart';
import 'models/voucher_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi voucher jika belum ada
  await initVouchers();

  runApp(const MyApp());
}

// -------------------- INIT VOUCHERS --------------------
Future<void> initVouchers() async {
  final existing = await LocalStorageService.getVouchers();

  if (existing.isEmpty) {
    List<Voucher> list = List.generate(20, (index) {
      double discount = ((index % 6) + 1) * 5; // 5% - 30%
      double minPurchase = 50000 + (index % 5) * 50000; // 50rb - 250rb

      return Voucher(
        id: 'VOUCHER${index + 1}',
        title: 'Diskon ${discount.toInt()}%',
        discount: discount,
        minPurchase: minPurchase, // ✅ FIX ERROR
        available: true,
      );
    });

    await LocalStorageService.saveVouchers(list);
  }
}

// -------------------- MAIN APP --------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toko Online',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const HomePage(),
    );
  }
}