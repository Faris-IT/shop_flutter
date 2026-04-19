import 'package:flutter/material.dart';
import 'package:new_project/pages/login_page.dart';
import 'package:new_project/pages/map_picker_page.dart';
import '../services/local_storage_service.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  int totalOrders = 0;
  int totalWishlist = 0;
  int userPoints = 0;
  String username = 'Guest';

  Map<String, dynamic> mainAddress = {
    "address": "Belum diatur",
    "lat": 0.0,
    "lng": 0.0,
  };

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      final orders = await LocalStorageService.getOrders();
      final wishlist = await LocalStorageService.getWishlist();
      final points = await LocalStorageService.getPoints();
      final name = await LocalStorageService.getUsername();
      final address = await LocalStorageService.getMainAddress();

      if (!mounted) return;

      setState(() {
        totalOrders = orders.length;
        totalWishlist = wishlist.length;
        userPoints = points;
        username = name;
        mainAddress = address;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat data')),
      );
    }
  }

  void _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    setState(() => isLoading = true);

    await LocalStorageService.clearCurrentUser();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _profileSection(),
                  _activitySection(),
                  _menuSection(),
                  _logoutButton(),
                ],
              ),
            ),
    );
  }

  // ================= PROFILE =================
  Widget _profileSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.orange,
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 30, color: Colors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Member',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= ACTIVITY =================
  Widget _activitySection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _activityItem('Pesanan', totalOrders, Icons.shopping_bag),
          _activityItem('Wishlist', totalWishlist, Icons.favorite),
          _activityItem('Poin', userPoints, Icons.star),
        ],
      ),
    );
  }

  Widget _activityItem(String title, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.orange),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ================= MENU =================
  Widget _menuSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.location_on, color: Colors.orange),
            title: const Text('Alamat Utama'),
            subtitle: Text(mainAddress['address'] ?? 'Belum diatur'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MapPickerPage(),
                ),
              );

              if (result is Map<String, dynamic>) {
                await LocalStorageService.setMainAddress(result);

                setState(() {
                  mainAddress = result;
                });
              }
            },
          ),
          const Divider(height: 1),

          const ListTile(
            leading: Icon(Icons.settings, color: Colors.orange),
            title: Text('Pengaturan'),
            trailing: Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  // ================= LOGOUT =================
  Widget _logoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : _logout,
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }
}