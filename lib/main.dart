import 'package:flutter/material.dart';
import 'package:new_project/data/user_data.dart';
import 'services/local_storage_service.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⚠️ STEP 10 — MIGRASI DUMMY USER (PENTING!)
  await _migrateDummyUsers();

  runApp(const MyApp());
}

// ⚠️ STEP 10 — Fungsi untuk migrasi dummy user
Future<void> _migrateDummyUsers() async {
  try {
    final users = await LocalStorageService.getUsers();

    if (users.isEmpty) {
      // Import dummyUsers dari user_data.dart
      await LocalStorageService.saveUsers(dummyUsers);
      debugPrint('✅ Migrasi dummy users berhasil: ${dummyUsers.length} user ditambahkan');
    } else {
      debugPrint('✅ Data users sudah ada: ${users.length} user tersimpan');
    }
  } catch (e) {
    debugPrint('❌ Gagal migrasi dummy users: $e');
  }
}

// -------------------- MAIN APP --------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Widget> _checkLogin() async {
    // Gunakan LocalStorageService untuk cek login
    final isLoggedIn = await LocalStorageService.isLoggedIn();
    
    if (isLoggedIn) {
      return const HomePage();
    } else {
      return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toko Online',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: FutureBuilder(
        future: _checkLogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Terjadi kesalahan'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Refresh the widget
                        final widget = const MyApp();
                        runApp(widget);
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          return snapshot.data ?? const LoginPage();
        },
      ),
    );
  }
}