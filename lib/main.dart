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
      return Voucher(
        id: 'VOUCHER${index + 1}',
        title: 'Diskon ${(index + 1) * 5}%', // Diskon 5%, 10%, dst
        discount: ((index + 1) * 5).toDouble(),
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